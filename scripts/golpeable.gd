class_name Golpeable
extends Area3D
## Algo que se puede golpear. Su forma de choque marca dónde.
## Lo que pasa al golpearlo se decide conectando «golpeado» en la escena.

signal golpeado(impulso: Vector3)


func golpear(impulso: Vector3) -> void:
	golpeado.emit(impulso)
