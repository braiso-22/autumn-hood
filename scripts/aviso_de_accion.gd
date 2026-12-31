class_name AvisoDeAccion
extends Control
## Destello sobre lo que el personaje tiene a mano, con la tecla que hay que pulsar a su derecha.
## Si no tiene nada a mano, destella más suave, y sin tecla, lo que se vea desde donde está. Hablando o leyendo no destella nada.

@export var camara: Camera3D
@export var jugador: Jugador
## Lo que tarda en aparecer o en irse.
@export_range(0.01, 2.0, 0.01, "suffix:s") var transicion := 0.2
## Fuerza del destello cuando es solo una pista.
@export_range(0.0, 1.0, 0.01) var fuerza_de_lejos := 0.85

var _objeto: Interactuable
var _abierto := 0.0
var _a_mano := 0.0
var _fuerza := 0.0

@onready var _estrella: ColorRect = %Estrella
@onready var _tecla: Control = %Tecla


func _process(delta: float) -> void:
	var paso := delta / transicion
	var a_mano := jugador.interactuable_a_mano()
	var elegido := a_mano if a_mano else _el_que_mas_se_ve()
	# Lo que destaca no espera a que se apague lo anterior.
	var de_golpe := elegido != null and elegido.destaca and elegido != _objeto
	if not is_instance_valid(_objeto) or _abierto <= 0.0 or de_golpe:
		_objeto = elegido
		_abierto = 0.0
		_a_mano = 0.0
	visible = _objeto != null
	if not visible:
		return
	# Para pasar de una cosa a otra, primero se apaga en la que estaba.
	var sigue := elegido == _objeto
	_abierto = move_toward(_abierto, 1.0 if sigue else 0.0, paso)
	_a_mano = move_toward(_a_mano, 1.0 if sigue and a_mano else 0.0, paso)
	if sigue:
		_fuerza = lerpf(_objeto.se_ve(jugador.global_position) * fuerza_de_lejos, 1.0, _a_mano)
	# Sale girando, como un destello.
	_estrella.rotation = (1.0 - ease(_abierto, 0.4)) * -PI / 2.0
	_estrella.visible = _objeto.con_destello
	_estrella.modulate = Color(_objeto.color_del_destello, _fuerza)
	_tecla.modulate.a = _a_mano
	scale = Vector2.ONE * lerpf(0.4, 1.0, ease(_abierto, 0.4))
	modulate.a = _abierto
	position = camara.unproject_position(_objeto.punto_del_aviso())


func _el_que_mas_se_ve() -> Interactuable:
	var elegido: Interactuable = null
	if jugador.ocupado():
		return elegido
	var mejor := 0.0
	for objeto: Interactuable in get_tree().get_nodes_in_group(Interactuable.GRUPO):
		var se_ve := objeto.se_ve(jugador.global_position)
		if se_ve > 0.0 and objeto.destaca:
			return objeto
		if se_ve > mejor:
			mejor = se_ve
			elegido = objeto
	return elegido
