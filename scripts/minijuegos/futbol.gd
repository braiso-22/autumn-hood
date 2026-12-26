class_name Futbol
extends Juego
## Fútbol: dos equipos, un balón y dos porterías. No hay fueras, porque el seto lo devuelve todo.

## Los sitios del saque para el equipo de la izquierda, en orden. El otro, al revés.
const SAQUE: Array[Vector2] = [Vector2(-3.0, 0.0), Vector2(-6.0, 2.2), Vector2(-6.0, -2.2), Vector2(-3.5, 4.0), Vector2(-3.5, -4.0)]
## Si está así de quieto y nadie lo toca en este rato, vuelve al centro.
const PARADO := 0.15

@export var pelota: Pelota
## La que defiende cada equipo.
@export var porterias: Array[Meta] = []
@export var punto_de_saque: Marker3D
@export var golpe_de_red: AudioStreamPlayer3D
@export_range(1.0, 60.0, 1.0, "suffix:s") var olvidado := 9.0

var _ultimo: Concursante
var _sin_tocar := 0.0


func _ready() -> void:
	for bando in porterias.size():
		porterias[bando].entra.connect(_al_marcar.bind(1 - bando))


func preparar(quienes: Array[Concursante], nivel: AjustesNpc) -> void:
	super(quienes, nivel)
	for cada in concursantes:
		(cada.jugador.get_node(^"Patada") as Patada).da.connect(_al_patear.bind(cada))


func porteria_de(bando: int) -> Meta:
	return porterias[bando]


## El balón no se mueve hasta el saque: al aparecer de golpe en su sitio, los personajes lo lanzarían.
func colocar() -> void:
	super()
	pelota.freeze = true
	_centrar()
	var cuantos: Array[int] = [0, 0]
	for cada in concursantes:
		var bando := cada.datos.bando
		var sitio := SAQUE[cuantos[bando] % SAQUE.size()]
		cuantos[bando] += 1
		_poner(cada, sitio if bando == 0 else -sitio, Vector2.ZERO)


func empezar() -> void:
	super()
	pelota.freeze = false


func a_la_vista() -> Array[Node3D]:
	return [pelota]


func _nuevo_cerebro(quien: Concursante, nivel: AjustesNpc) -> Cerebro:
	return CerebroDeFutbol.new(quien, nivel, self)


func _physics_process(delta: float) -> void:
	super(delta)
	if not _en_marcha:
		return
	_sin_tocar = _sin_tocar + delta if pelota.linear_velocity.length() < PARADO else 0.0
	if _sin_tocar > olvidado or pelota.global_position.y < -1.0:
		_centrar()


func _centrar() -> void:
	_ultimo = null
	_sin_tocar = 0.0
	pelota.linear_velocity = Vector3.ZERO
	pelota.angular_velocity = Vector3.ZERO
	pelota.global_position = punto_de_saque.global_position
	pelota.reset_physics_interpolation()


func _al_patear(objetivo: Golpeable, quien: Concursante) -> void:
	if objetivo.get_parent() == pelota:
		_ultimo = quien


func _al_marcar(bando: int) -> void:
	if not _en_marcha:
		return
	golpe_de_red.global_position = pelota.global_position
	golpe_de_red.play()
	if _ultimo == null:
		punto.emit(bando, null, "¡Gol!")
	elif _ultimo.datos.bando == bando:
		punto.emit(bando, _ultimo, "¡Gol de %s!" % _ultimo.datos.nombre)
	else:
		punto.emit(bando, null, "¡%s, en propia puerta!" % _ultimo.datos.nombre)
