class_name Manejo
extends RefCounted
## Quién lleva a un personaje: hacia dónde quiere ir y qué pulsa. Este no lo lleva nadie.


## Por el suelo, con largo de 0 a 1.
func rumbo() -> Vector2:
	return Vector2.ZERO


func mantiene_correr() -> bool:
	return false


## Si con ese evento empieza a pulsar la acción.
func pulsa(_accion: StringName, _evento: InputEvent) -> bool:
	return false


## Que lo note en las manos, si se puede. La fuerza va de 0 a 1.
func vibrar(_fuerza: float, _segundos: float) -> void:
	pass
