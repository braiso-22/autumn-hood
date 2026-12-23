class_name CamaraSeguimiento
extends Camera3D
## Acompaña al jugador sin girar: se mueve y se para exactamente a la vez que él.
## El ángulo y la distancia son los que tenga la cámara respecto a él en la escena.

@export var objetivo: Node3D

var _desfase: Vector3


func _ready() -> void:
	_desfase = global_position - objetivo.global_position
	# Después del jugador, para usar su posición de este mismo paso.
	process_physics_priority = 1


func _physics_process(_delta: float) -> void:
	global_position = objetivo.global_position + _desfase
