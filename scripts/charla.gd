class_name Charla
extends Control
## La conversación con un vecino: se elige qué preguntarle entre unas cuantas cosas, y contesta en el cuadro de diálogo.
## Con quién se habla se decide conectando a «hablar_con» los vecinos de la escena.

@export var jugador: Jugador
@export var camara: CamaraSeguimiento
@export var cuadro: CuadroDeDialogo
@export var opcion: PackedScene
## Las preguntas que se ofrecen a la vez.
@export_range(1, 6) var cuantas := 4
## Lo que tarda la cámara en ir hacia el vecino, y en volver.
@export_range(0.05, 3.0, 0.05, "suffix:s") var al_acercarse := 0.7

## Null si no se está hablando con nadie.
var _conversacion: Conversacion
## Lo que está diciendo es lo último.
var _se_despide := false

@onready var _nombre: Control = %Nombre
@onready var _texto_del_nombre: Label = %TextoDelNombre
@onready var _caja: Control = %Caja
@onready var _opciones: Container = %Opciones
@onready var _adios: Button = %Adios


func _ready() -> void:
	hide()
	_adios.pressed.connect(_acabar)
	cuadro.cerrado.connect(_al_callarse)
	cuadro.item_rect_changed.connect(_poner_el_nombre)


func hablar_con(vecino: Vecino) -> void:
	_conversacion = vecino.conversar(jugador.memoria)
	_texto_del_nombre.text = vecino.ficha.nombre
	_se_despide = false
	camara.ver_desde(vecino.plano, al_acercarse)
	show()
	_que_diga(_conversacion.saludar())


func _input(evento: InputEvent) -> void:
	if not _esperando():
		return
	if evento.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_acabar()
	elif evento.is_action_pressed(&"accion_principal") and not evento is InputEventMouse:
		# La misma tecla con la que se pasa el diálogo, aunque se haya cambiado. Con el ratón se pulsa la que tenga debajo.
		var elegida := get_viewport().gui_get_focus_owner() as OpcionDeCharla
		if elegida:
			get_viewport().set_input_as_handled()
			elegida.pressed.emit()


## El menú de pausa se lleva el foco. Al volver, se recupera.
func _process(_delta: float) -> void:
	if _esperando() and get_viewport().gui_get_focus_owner() == null:
		_enfocar()


## Es el turno de quien juega.
func _esperando() -> bool:
	return _conversacion != null and _caja.visible


func _que_diga(dialogo: Dialogo) -> void:
	_caja.hide()
	_nombre.show()
	cuadro.abrir(dialogo)
	_poner_el_nombre()


## El cuadro libera al personaje al cerrarse, pero la charla sigue. También se cierra cuando no se habla con nadie.
func _al_callarse() -> void:
	if _conversacion == null:
		return
	if _se_despide:
		_acabar()
		return
	jugador.ocupar()
	_dar_el_turno()


func _dar_el_turno() -> void:
	_nombre.hide()
	for vieja in _opciones.get_children():
		_opciones.remove_child(vieja)
		vieja.queue_free()
	for respuesta in _conversacion.sugerencias(cuantas):
		var boton: OpcionDeCharla = opcion.instantiate()
		boton.text = respuesta.pregunta
		boton.pressed.connect(_responder.bind(respuesta))
		_opciones.add_child(boton)
	_caja.show()
	_enfocar()


func _responder(respuesta: Respuesta) -> void:
	_se_despide = respuesta.se_despide
	_que_diga(_conversacion.dar(respuesta))


func _enfocar() -> void:
	(_opciones.get_child(0) as Control if _opciones.get_child_count() > 0 else _adios).grab_focus()


func _acabar() -> void:
	_conversacion = null
	_caja.hide()
	hide()
	camara.volver(al_acercarse)
	jugador.liberar()


## Pegado a la esquina del cuadro, que crece hacia arriba con lo que tenga que decir.
func _poner_el_nombre() -> void:
	_nombre.global_position = cuadro.global_position + Vector2(22.0, 8.0 - _nombre.size.y)
