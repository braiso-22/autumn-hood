class_name Proyectil
extends RigidBody3D
## Algo que cae del cielo y se puede patear: una bellota o una bomba. Mientras cae, una sombra avisa de dónde, y tira a quien pille debajo.
## Con un castañazo, le hace daño al gigante si llega a darle. Al portero de los campos solo lo enfada, y si llega
## rodando ni eso.

## Ya no está: ha dado, ha explotado o se ha quedado sin usar.
signal gastado
## Ha pillado a alguien debajo.
signal cae_encima(jugador: Jugador)

## Más despacio que esto ya no hace daño.
const RAPIDEZ_MINIMA := 1.5
## Por encima de la hierba, para que no la tape.
const ALTURA_DE_LA_SOMBRA := 0.12

## La bomba. Es lo único que mata al gigante.
@export var explota := false
@export_range(1.0, 30.0, 0.5, "suffix:m") var altura := 8.5
## Lo que aguanta en el suelo sin que nadie la toque. Cero si es para siempre.
@export_range(0.0, 120.0, 0.5, "suffix:s") var dura := 11.0
## Lo que aguanta desde la última patada.
@export_range(0.0, 30.0, 0.5, "suffix:s") var dura_pateada := 4.0
## Tira a quien pille debajo. Si no, solo avisa.
@export var tira := true
## Al caer encima del personaje, lo que lo manda hacia atrás y hacia arriba.
@export var empujon := Vector2(4.5, 1.5)
@export var modelo: Node3D
@export var golpeable: Golpeable
## Se queda en el suelo, donde va a caer.
@export var sombra: Node3D
## Lo que crece dentro de ella según se acerca.
@export var mancha: Node3D
@export var bote: AudioStreamPlayer3D
@export_group("Al romperse")
@export var rotura: AudioStreamPlayer3D
@export var trozos: CPUParticles3D
## Vacío si no da luz al romperse.
@export var fogonazo: Light3D

var _cayendo := true
var _castanazo := false
var _roto := false
## Lo que le queda en el suelo. Infinito si no se gasta.
var _queda := INF
var _suelo := 0.0


func _ready() -> void:
	body_entered.connect(_al_chocar)
	golpeable.monitorable = false
	sombra.top_level = true


## Cae desde arriba justo en ese sitio del suelo.
func caer_en(sitio: Vector3) -> void:
	_suelo = sitio.y
	global_position = sitio + Vector3.UP * altura
	rotation = Vector3(randf() * 0.6, randf() * TAU, randf() * 0.6)
	sombra.global_position = sitio + Vector3.UP * ALTURA_DE_LA_SOMBRA
	mancha.scale = Vector3(0.01, 1.0, 0.01)
	reset_physics_interpolation()
	sombra.reset_physics_interpolation()


## El golpe manda: lo que llevara se olvida, como en la pelota.
func recibir(impulso: Vector3, fuerte: bool) -> void:
	_castanazo = fuerte
	_queda = dura_pateada if dura_pateada > 0.0 else INF
	linear_velocity = impulso / mass
	if not fuerte:
		bote.play()


func _physics_process(delta: float) -> void:
	if _roto:
		return
	if _cayendo:
		var falta := clampf((global_position.y - _suelo) / altura, 0.0, 1.0)
		var cuanto := lerpf(1.0, 0.1, falta)
		mancha.scale = Vector3(cuanto, 1.0, cuanto)
		return
	if _castanazo and linear_velocity.length() < RAPIDEZ_MINIMA:
		_castanazo = false
	_queda -= delta
	if _queda <= 0.0:
		_encogerse()


func _al_chocar(con: Node) -> void:
	if _roto:
		return
	if _cayendo:
		if con is Jugador:
			_caerle_encima(con)
		_posarse.call_deferred()
	elif con is Gigante and _castanazo:
		(con as Gigante).recibir(self)
		romper.call_deferred()
	elif con is Portero and _castanazo:
		(con as Portero).enfadarse()


func _caerle_encima(jugador: Jugador) -> void:
	cae_encima.emit(jugador)
	if not tira:
		return
	var hacia := jugador.global_position - global_position
	hacia.y = 0.0
	var rumbo := Vector3.BACK.rotated(Vector3.UP, randf() * TAU) if hacia.is_zero_approx() else hacia.normalized()
	jugador.derribar(rumbo * empujon.x + Vector3.UP * empujon.y)


func _posarse() -> void:
	_cayendo = false
	_queda = dura if dura > 0.0 else INF
	sombra.hide()
	golpeable.monitorable = true
	bote.play()


func cayendo() -> bool:
	return _cayendo


func en_el_suelo() -> bool:
	return not _cayendo and not _roto


## Se va sin estallar, esté donde esté.
func desaparecer() -> void:
	if _roto:
		return
	sombra.hide()
	_encogerse()


## Desde ahora le queda ese rato, y si vuelven a darle, otra vez ese rato.
func durar(segundos: float) -> void:
	dura_pateada = segundos
	_queda = segundos


## Estalla, o se parte. Si se pide desde un choque, hay que esperar a que acabe ese paso.
func romper() -> void:
	if _roto:
		return
	_retirar()
	modelo.hide()
	trozos.emitting = true
	rotura.play()
	if explota:
		get_tree().call_group(Vibracion.GRUPO, &"explotar", global_position)
	if fogonazo:
		fogonazo.show()
		create_tween().tween_property(fogonazo, ^"light_energy", 0.0, 0.5)
	await get_tree().create_timer(maxf(trozos.lifetime, rotura.stream.get_length())).timeout
	queue_free()


func _encogerse() -> void:
	_retirar()
	var paso := create_tween()
	paso.tween_property(modelo, ^"scale", Vector3.ONE * 0.01, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	paso.tween_callback(queue_free)


func _retirar() -> void:
	_roto = true
	freeze = true
	collision_mask = 0
	golpeable.monitorable = false
	gastado.emit()
