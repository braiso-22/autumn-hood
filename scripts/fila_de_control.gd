class_name FilaDeControl
extends Button
## Una acción y su tecla. Al pulsarla espera la siguiente tecla o botón del ratón y se lo pone. Escape la deja como estaba.
## Jugando con mando enseña su botón, y no se cambia.

@export var accion: StringName
@export var nombre: String

@onready var _nombre: Label = %Nombre
@onready var _tecla: TeclaDeAccion = %Tecla
@onready var _espera: Label = %Espera


func _ready() -> void:
	_nombre.text = nombre
	_tecla.accion = accion
	pressed.connect(func() -> void: _escuchar(not Controles.con_mando()))
	Controles.cambiados.connect(_escuchar.bind(false))
	_escuchar(false)


func _input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		return
	# Mientras espera, nadie más se entera de lo que se pulsa.
	get_viewport().set_input_as_handled()
	if evento.is_action_pressed(&"ui_cancel"):
		_escuchar(false)
		return
	var elegida := Controles.elegida(evento)
	if elegida:
		_escuchar(false)
		Controles.cambiar(accion, elegida)


func _escuchar(si: bool) -> void:
	set_process_input(si)
	_espera.visible = si
	_tecla.visible = not si
