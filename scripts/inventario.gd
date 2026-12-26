class_name Inventario
extends Control
## Para el juego, lo oscurece un poco y enseña en cuadrados lo que lleva el personaje. Solo se mira.
## Funciona con el juego parado, así que su modo de proceso en la escena es «Always».

signal abierto

const TECLA := &"inventario"

@export var jugador: Jugador
@export var casilla: PackedScene
## Lo que tarda en aparecer o en irse.
@export_range(0.01, 1.0, 0.01, "suffix:s") var transicion := 0.12

var _abierto := false
var _paso: Tween

@onready var _casillas: Container = %Casillas
@onready var _lista: ScrollContainer = %Lista
@onready var _nada: Control = %Nada


func _ready() -> void:
	hide()


func _input(evento: InputEvent) -> void:
	if evento.is_echo():
		return
	if _abierto and (Input.is_action_just_pressed_by_event(TECLA, evento) or Input.is_action_just_pressed_by_event(&"ui_cancel", evento)):
		get_viewport().set_input_as_handled()
		_cerrar()
	elif not _abierto and Input.is_action_just_pressed_by_event(TECLA, evento) and _se_puede_abrir():
		get_viewport().set_input_as_handled()
		_abrir()


## Ni leyendo, ni dormido, ni a medio cambiar de zona, ni con el menú abierto.
func _se_puede_abrir() -> bool:
	return not jugador.ocupado() and not Viaje.visible and not get_tree().paused


func _abrir() -> void:
	_abierto = true
	get_tree().paused = true
	_rellenar()
	show()
	_fundir(1.0)
	abierto.emit()


func _cerrar() -> void:
	_abierto = false
	get_tree().paused = false
	_fundir(0.0)


func _rellenar() -> void:
	for vieja in _casillas.get_children():
		vieja.queue_free()
	var objetos := jugador.mochila.objetos()
	for objeto in objetos:
		var nueva: Casilla = casilla.instantiate()
		_casillas.add_child(nueva)
		nueva.mostrar(objeto, jugador.mochila.cuantos(objeto))
	_lista.visible = not objetos.is_empty()
	_lista.scroll_vertical = 0
	_nada.visible = objetos.is_empty()


func _fundir(hasta: float) -> void:
	if _paso:
		_paso.kill()
	_paso = create_tween()
	_paso.tween_property(self, ^"modulate:a", hasta, transicion).from(1.0 - hasta)
	if is_zero_approx(hasta):
		_paso.tween_callback(hide)
