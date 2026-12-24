class_name Susurro
extends Control
## Mensaje misterioso al pie de la pantalla, sobre una franja con trama de cómic. No para el juego.
## Cuándo sale y qué lo quita se decide conectando señales en la escena. Nunca salen dos a la vez.

const GRUPO := &"susurros"

@export var jugador: Jugador
## Sale cada vez que se pide, y no solo la primera.
@export var repetible := false
## Solo sale si el personaje no tiene nada a mano: para lo que habla de la acción principal, que si no lo usaría.
@export var con_las_manos_libres := false
## Solo sale si el personaje ya ha esprintado alguna vez, aunque fuera antes de pedirlo: para lo que da por hecho que se sabe correr.
@export var sabiendo_correr := false
## Lo que tarda en salir desde que se pide.
@export_range(0.0, 120.0, 0.1, "suffix:s") var espera := 1.0
## Lo que aguanta en pantalla si nada lo quita antes.
@export_range(1.0, 60.0, 0.5, "suffix:s") var duracion := 12.0
## Lo que tarda en aparecer o en irse.
@export_range(0.01, 3.0, 0.01, "suffix:s") var transicion := 0.9

var _tiempo := 0.0
var _acabado := false
var _abierto := 0.0
var _ha_corrido := false

@onready var _trama: ColorRect = %Trama
@onready var _texto: Control = %Texto


func _ready() -> void:
	add_to_group(GRUPO)
	hide()
	set_process(false)
	_trama.resized.connect(_medir)
	jugador.esprinta.connect(func() -> void: _ha_corrido = true)


func mostrar() -> void:
	_medir()
	if repetible:
		_acabado = false
		_tiempo = 0.0
	set_process(true)


## Ya no hace falta: si está en pantalla se va, y si no ha salido, no sale. Uno repetible sí, si se vuelve a pedir.
func acabar() -> void:
	_acabado = true
	if not is_processing():
		_retirar()


func _process(delta: float) -> void:
	# Mientras no viene a cuento se esconde, y ese rato no cuenta.
	var viene_a_cuento := _viene_a_cuento()
	if viene_a_cuento:
		_tiempo += delta
	_acabado = _acabado or _tiempo >= espera + duracion
	var sale := viene_a_cuento and not _acabado and _tiempo >= espera
	_abierto = move_toward(_abierto, 1.0 if sale else 0.0, delta / transicion)
	if _acabado and is_zero_approx(_abierto):
		_retirar()
		return
	visible = _abierto > 0.0
	# Primero crece la trama y después asoma el texto.
	_poner(&"abierto", ease(_abierto, 0.4))
	_texto.modulate.a = smoothstep(0.4, 1.0, _abierto)


func _retirar() -> void:
	if repetible:
		hide()
		set_process(false)
	else:
		queue_free()


func _viene_a_cuento() -> bool:
	if jugador.ocupado() or _hay_otro():
		return false
	if sabiendo_correr and not _ha_corrido:
		return false
	return not con_las_manos_libres or jugador.interactuable_a_mano() == null


func _hay_otro() -> bool:
	for otro: Susurro in get_tree().get_nodes_in_group(GRUPO):
		if otro != self and otro.visible:
			return true
	return false


func _medir() -> void:
	_poner(&"medida", _trama.size)


func _poner(parametro: StringName, valor: Variant) -> void:
	(_trama.material as ShaderMaterial).set_shader_parameter(parametro, valor)
