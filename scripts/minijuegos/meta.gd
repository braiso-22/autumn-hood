class_name Meta
extends Area3D
## El interior de una portería. Avisa cuando la pelota ya está dentro del todo.

signal entra

## De quién es: quien la defiende.
@export var distintivo: Distintivo
## Donde se ve, encima del larguero.
@export var cartel: MeshInstance3D


func _ready() -> void:
	cartel.mesh = distintivo.malla(0.34)
	var pintura := distintivo.pintura()
	pintura.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.material_override = pintura
	body_entered.connect(_al_entrar)


func _al_entrar(cuerpo: Node3D) -> void:
	if cuerpo is Pelota:
		entra.emit()
