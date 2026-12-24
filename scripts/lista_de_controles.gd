class_name ListaDeControles
extends Control
## La lista de las teclas, para cambiarlas una a una. Las filas están puestas en la escena.

signal cerrada

## Las teclas con las que juega el creador, en lo que cambian de las de serie.
@export var del_creador: Dictionary[StringName, InputEvent] = {}

@onready var _filas: Container = %Filas
@onready var _creador: Button = %Creador
@onready var _de_serie: Button = %DeSerie
@onready var _volver: Button = %Volver


func _ready() -> void:
	_creador.pressed.connect(func() -> void: Controles.restaurar(del_creador))
	_de_serie.pressed.connect(func() -> void: Controles.restaurar())
	_volver.pressed.connect(cerrada.emit)


func abrir() -> void:
	show()
	(_filas.get_child(0) as Control).grab_focus()
