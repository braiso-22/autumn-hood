class_name Golpeable
extends Area3D
## Algo que se puede golpear. Su forma de choque marca dónde.
## Lo que pasa al golpearlo se decide conectando «golpeado» en la escena.

## Un golpe fuerte es un castañazo.
signal golpeado(impulso: Vector3, fuerte: bool)
## Además de «golpeado», cuando el golpe es fuerte.
signal castanazo(impulso: Vector3)


func golpear(impulso: Vector3, fuerte: bool) -> void:
	golpeado.emit(impulso, fuerte)
	if fuerte:
		castanazo.emit(impulso)
