class_name Recogible
extends Node
## Hace que el interactuable del que cuelga se pueda coger: entrega su objeto y desaparece del mundo.

signal recogido(objeto: Objeto)

@export var objeto: Objeto


func coger() -> void:
	recogido.emit(objeto)
	get_parent().queue_free()
