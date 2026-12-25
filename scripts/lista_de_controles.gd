class_name ListaDeControles
extends Control
## La lista de las teclas, para cambiarlas una a una. Las filas están puestas en la escena.
## Jugando con mando enseña los botones, y solo se mira.

signal cerrada

## Las teclas con las que juega el creador, en lo que cambian de las de serie.
@export var del_creador: Dictionary[StringName, InputEvent] = {}

@onready var _filas: Container = %Filas
@onready var _botones: Control = %Botones
@onready var _creador: Button = %Creador
@onready var _de_serie: Button = %DeSerie
@onready var _volver: Button = %Volver


func _ready() -> void:
	_creador.pressed.connect(func() -> void: Controles.restaurar(del_creador))
	_de_serie.pressed.connect(func() -> void: Controles.restaurar())
	_volver.pressed.connect(cerrada.emit)
	Controles.cambiados.connect(_segun_con_que_se_juegue)
	_segun_con_que_se_juegue()


func abrir() -> void:
	show()
	_elegir_la_primera()


func _elegir_la_primera() -> void:
	(_filas.get_child(0) as Control).grab_focus()


func _segun_con_que_se_juegue() -> void:
	# Al esconderse el botón elegido no quedaría ninguno, y con el mando no se podría seguir.
	var se_pierde := Controles.con_mando() and (_creador.has_focus() or _de_serie.has_focus())
	_botones.visible = not Controles.con_mando()
	if se_pierde:
		_elegir_la_primera()
