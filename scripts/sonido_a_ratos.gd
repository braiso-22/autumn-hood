class_name SonidoARatos
extends AudioStreamPlayer3D
## Suena de vez en cuando, con una espera al azar entre una vez y la siguiente.

## Espera mínima y máxima, en segundos, contada desde que empieza a sonar.
@export var espera := Vector2(5, 10)


# Un temporizador propio, y no uno del árbol, para que se pare con la zona cuando se sale de ella.
@onready var _reloj := Timer.new()


func _ready() -> void:
	_reloj.one_shot = true
	_reloj.timeout.connect(_sonar)
	add_child(_reloj)
	_esperar()


func _esperar() -> void:
	_reloj.start(randf_range(espera.x, espera.y))


func _sonar() -> void:
	play()
	_esperar()
