class_name FilaDeControl
extends Button
## Una acción y su tecla. Al pulsarla espera la siguiente tecla o botón del ratón y se lo pone. Escape la deja como estaba.
## Jugando con mando es igual con sus botones, y Start la deja como estaba. Las que no se cambian no se pueden elegir.

## Lo que se ven las que no se pueden elegir.
const APAGADA := 0.5

@export var accion: StringName
@export var nombre: String

@onready var _nombre: Label = %Nombre
@onready var _tecla: TeclaDeAccion = %Tecla
@onready var _espera: Label = %Espera


func _ready() -> void:
	_nombre.text = nombre
	_tecla.accion = accion
	pressed.connect(_escuchar.bind(true))
	Controles.cambiados.connect(_segun_con_que_se_juegue)
	_segun_con_que_se_juegue()


func _input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		return
	# Mientras espera, nadie más se entera de lo que se pulsa.
	get_viewport().set_input_as_handled()
	# Y no la de volver de los menús, que en el mando es un botón que se puede elegir.
	if evento.is_action_pressed(Controles.PAUSA):
		_escuchar(false)
		return
	var elegida := Controles.elegida(evento)
	if elegida:
		_escuchar(false)
		Controles.cambiar(accion, elegida)


func _segun_con_que_se_juegue() -> void:
	var se_cambia := Controles.se_cambia(accion)
	disabled = not se_cambia
	focus_mode = Control.FOCUS_ALL if se_cambia else Control.FOCUS_NONE
	modulate.a = 1.0 if se_cambia else APAGADA
	_espera.text = "Pulsa un botón…" if Controles.con_mando() else "Pulsa una tecla…"
	_escuchar(false)


func _escuchar(si: bool) -> void:
	set_process_input(si)
	_espera.visible = si
	_tecla.visible = not si
