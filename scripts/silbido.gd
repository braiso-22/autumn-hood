class_name Silbido
extends AudioStreamPlayer3D
## El aire de una patada que no da a nada: suave, y rasposo si era de las fuertes.

@export var ajustes: AjustesPatada
@export var suave: AudioStream
@export var rasposo: AudioStream


func sonar(fuerza: float) -> void:
	stream = rasposo if ajustes.es_castanazo(fuerza) else suave
	play()
