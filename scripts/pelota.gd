class_name Pelota
extends RigidBody3D
## Pelota de tela rellena: sale disparada con los golpes, se aplasta, y suena al botar y al rodar por la hierba.
## Si vuelve contra alguien o se queda encajada entre alguien y una pared, se va hacia un lado.

@export_group("Al aplastarse")
@export var modelo: Node3D
## Lo que se aplasta con cada m/s de golpe, hasta «maximo».
@export_range(0.0, 0.2, 0.001) var por_velocidad := 0.035
@export_range(0.0, 0.9, 0.01) var maximo := 0.45
## Lo rápido que tiembla y lo pronto que se calma.
@export_range(1.0, 100.0, 1.0) var temblor := 38.0
@export_range(1.0, 50.0, 0.5) var calma := 11.0
@export_group("Al botar")
@export var bote: AudioStreamPlayer3D
## Por debajo de esta velocidad, el choque no suena.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var bote_minimo := 0.8
@export_range(0.1, 30.0, 0.1, "suffix:m/s") var bote_maximo := 8.0
## Los golpes que la lancen más rápido no suenan a pelota: de esos se oye el castañazo.
@export_range(0.0, 50.0, 0.1, "suffix:m/s") var golpe_maximo := 10.0
@export_group("En la hierba")
@export var hierba: AudioStreamPlayer3D
## Suena una vez por cada tramo rodado, como una pisada, pero nunca más a menudo que «hierba_descanso».
@export_range(0.1, 5.0, 0.05, "suffix:m") var hierba_tramo := 0.6
@export_range(0.0, 1.0, 0.01, "suffix:s") var hierba_descanso := 0.15
## Volumen a la velocidad de «bote_maximo»; más despacio, suena menos.
@export_range(-60.0, 0.0, 0.5, "suffix:dB") var hierba_volumen := -6.0
@export_group("Al volver contra alguien")
## Más despacio que esto no se desvía, salvo que esté encajada.
@export_range(0.0, 10.0, 0.05, "suffix:m/s") var desvio_minimo := 0.15
## Sale hacia el lado al menos así de rápido, para que le dé para apartarse.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var desvio_velocidad := 2.2

var _velocidad_anterior := Vector3.ZERO
var _aplastada := 0.0
var _hacia := Vector3.UP
var _tiempo := 0.0
var _rodado := 0.0
var _desde_la_hierba := 0.0


func _ready() -> void:
	body_entered.connect(_al_chocar)


func _physics_process(delta: float) -> void:
	_esquivar()
	_rodar(delta)
	_velocidad_anterior = linear_velocity
	if is_zero_approx(_aplastada):
		return
	_tiempo += delta
	var ahora := _aplastada * exp(-calma * _tiempo) * cos(temblor * _tiempo)
	if _aplastada * exp(-calma * _tiempo) < 0.005:
		_aplastada = 0.0
		ahora = 0.0
	modelo.basis = global_basis.inverse() * _deformada(ahora) * global_basis


## El golpe manda: lo que llevara la pelota se olvida, para que la misma patada la mande siempre igual de lejos.
func recibir(impulso: Vector3) -> void:
	linear_velocity = impulso / mass
	_velocidad_anterior = linear_velocity
	_aplastar(linear_velocity)
	if linear_velocity.length() <= golpe_maximo:
		_sonar(linear_velocity.length())


func _al_chocar(_con: Node) -> void:
	var golpe := linear_velocity - _velocidad_anterior
	var rapidez := golpe.length()
	if rapidez < bote_minimo:
		return
	_aplastar(golpe)
	_sonar(rapidez)


func _sonar(rapidez: float) -> void:
	bote.volume_db = linear_to_db(clampf(rapidez / bote_maximo, 0.0, 1.0))
	bote.play()
	_rozar_hierba(rapidez)


func _rodar(delta: float) -> void:
	_desde_la_hierba += delta
	if get_contact_count() == 0:
		return
	var rapidez := Vector2(linear_velocity.x, linear_velocity.z).length()
	_rodado += rapidez * delta
	if _rodado >= hierba_tramo:
		_rozar_hierba(rapidez)


func _rozar_hierba(rapidez: float) -> void:
	if _desde_la_hierba < hierba_descanso:
		return
	_rodado = 0.0
	_desde_la_hierba = 0.0
	hierba.volume_db = hierba_volumen + linear_to_db(clampf(rapidez / bote_maximo, 0.1, 1.0))
	hierba.play()


## Se mira mientras se tocan y no solo al chocar, porque entre alguien y una pared puede no llegar a separarse.
func _esquivar() -> void:
	for cuerpo in get_colliding_bodies():
		if not cuerpo is CharacterBody3D:
			continue
		var hacia: Vector3 = cuerpo.global_position - global_position
		var rumbo := Vector2(hacia.x, hacia.z).normalized()
		var venia := Vector2(_velocidad_anterior.x, _velocidad_anterior.z)
		if venia.dot(rumbo) < desvio_minimo and _cabe_hacia(-rumbo):
			continue
		# Hacia el lado al que ya iba; si viene de frente, a cualquiera. Si por ahí no cabe, al otro.
		var lado := rumbo.orthogonal()
		var de_lado := venia.dot(lado)
		if de_lado < 0.0 or (is_zero_approx(de_lado) and randf() < 0.5):
			lado = -lado
		if not _cabe_hacia(lado):
			lado = -lado
		var salida := lado * maxf(venia.length(), desvio_velocidad)
		linear_velocity = Vector3(salida.x, linear_velocity.y, salida.y)


func _cabe_hacia(rumbo: Vector2) -> bool:
	# Un poco levantada, para que no cuente el suelo en el que se apoya.
	return not test_move(global_transform.translated(Vector3.UP * 0.03), Vector3(rumbo.x, 0.0, rumbo.y) * 0.1)


func _aplastar(golpe: Vector3) -> void:
	_aplastada = minf(golpe.length() * por_velocidad, maximo)
	_hacia = golpe.normalized()
	_tiempo = 0.0


## Más corta en la dirección del golpe y más ancha en las otras, sin cambiar de volumen.
func _deformada(cuanto: float) -> Basis:
	var largo := 1.0 - cuanto
	var ancho := 1.0 / sqrt(largo)
	var giro := Basis(Quaternion(Vector3.UP, _hacia))
	return giro * Basis.from_scale(Vector3(ancho, largo, ancho)) * giro.inverse()
