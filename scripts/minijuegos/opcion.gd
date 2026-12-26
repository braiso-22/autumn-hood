class_name Opcion
extends Button
## Un botón con varios valores: al pulsarlo pasa al siguiente, y con izquierda y derecha se recorren.

signal cambiada(cual: int)

@export var nombre := ""

var _valores: Array[String] = []
var _cual := 0


func _ready() -> void:
	pressed.connect(_mover.bind(1))


## Sin avisar.
func poner(valores: Array[String], cual: int) -> void:
	_valores = valores
	_cual = clampi(cual, 0, valores.size() - 1)
	text = "%s:  ‹  %s  ›" % [nombre, _valores[_cual]]


func _gui_input(evento: InputEvent) -> void:
	if disabled:
		return
	for lado: StringName in [&"ui_left", &"ui_right"]:
		if evento.is_action_pressed(lado, true):
			_mover(-1 if lado == &"ui_left" else 1)
			accept_event()


func _mover(cuanto: int) -> void:
	poner(_valores, posmod(_cual + cuanto, _valores.size()))
	cambiada.emit(_cual)
