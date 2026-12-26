class_name Retumbo
extends Node
## Reparte por la casa lo que retumba una cosa: tiemblan la cámara y todas las demás.

@export var camara: CamaraSeguimiento
@export var cosas: Array[Reaccion] = []


func _ready() -> void:
	for cosa in cosas:
		cosa.retumba.connect(_retumbar.bind(cosa))


func _retumbar(fuerza: float, segundos: float, culpable: Reaccion) -> void:
	camara.temblar(fuerza, segundos)
	for cosa in cosas:
		if cosa != culpable:
			cosa.temblar(fuerza)
