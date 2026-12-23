class_name Pasos
extends AudioStreamPlayer3D
## Suena una pisada cada vez que un pie toca el suelo.

## Animaciones en las que se pisa. En todas, un pie pisa al empezar el ciclo y el otro a la mitad.
const CON_PASOS: Array[StringName] = [&"andar", &"dash"]
const PISADAS_POR_CICLO := 2

@export var animacion: AnimationPlayer

var _ultima := -1


func _process(_delta: float) -> void:
	if not StringName(animacion.current_animation) in CON_PASOS:
		_ultima = -1
		return
	var pisada := int(animacion.current_animation_position / animacion.current_animation_length * PISADAS_POR_CICLO) % PISADAS_POR_CICLO
	if pisada != _ultima:
		_ultima = pisada
		play()
