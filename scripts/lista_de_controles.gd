class_name ListaDeControles
extends Control
## La lista de las teclas, para cambiarlas una a una. Las filas están puestas en la escena.
## Jugando con mando son sus botones los que enseña y se cambian.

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
	Controles.cambiados.connect(_segun_con_que_se_juegue)
	_segun_con_que_se_juegue()


func abrir() -> void:
	show()
	_elegir_la_primera()


## De las que se pueden elegir.
func _elegir_la_primera() -> void:
	for fila: FilaDeControl in _filas.get_children():
		if not fila.disabled:
			fila.grab_focus()
			return


func _segun_con_que_se_juegue() -> void:
	# Los del creador son solo teclas.
	_creador.visible = not Controles.con_mando()
	# Si estaba elegido él, o una fila que con el mando no se cambia, no queda nada elegido y no se podría seguir.
	if is_visible_in_tree() and not get_viewport().gui_get_focus_owner():
		_elegir_la_primera()
