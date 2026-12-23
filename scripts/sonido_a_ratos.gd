class_name SonidoARatos
extends AudioStreamPlayer3D
## Suena de vez en cuando, con una espera al azar entre una vez y la siguiente.

## Espera mínima y máxima, en segundos, contada desde que empieza a sonar.
@export var espera := Vector2(5, 10)


func _ready() -> void:
	_esperar()


func _esperar() -> void:
	get_tree().create_timer(randf_range(espera.x, espera.y), false).timeout.connect(_sonar)


func _sonar() -> void:
	play()
	_esperar()
