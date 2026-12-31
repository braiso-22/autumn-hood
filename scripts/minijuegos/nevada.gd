class_name Nevada
extends Node3D
## Pone nieve encima de los árboles que cuelgan de él.

const HOJAS := ^"hojas"

@export var hojas_nevadas: Material


func _ready() -> void:
	for arbol in get_children():
		(arbol.get_node(HOJAS) as MeshInstance3D).material_override = hojas_nevadas
