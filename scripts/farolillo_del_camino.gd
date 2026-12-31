class_name FarolilloDelCamino
extends Node3D
## Un farolillo de los caminos, que se puede apagar y encender poco a poco.

@export var luz: OmniLight3D
@export var cristal: MeshInstance3D
## De 0, apagado, a 1.
@export_range(0.0, 1.0, 0.01) var alumbra := 1.0:
	set(valor):
		alumbra = valor
		if is_node_ready():
			_alumbrar()

const EMISION := &"shader_parameter/emision"

@onready var _energia := luz.light_energy
@onready var _encendido: ShaderMaterial = cristal.material_override
## Aparte, que el del cristal es de todos los faroles.
@onready var _a_medias: ShaderMaterial = _encendido.duplicate()


func _ready() -> void:
	_alumbrar()


func _alumbrar() -> void:
	luz.visible = alumbra > 0.0
	luz.light_energy = _energia * alumbra
	_a_medias.set(EMISION, float(_encendido.get(EMISION)) * alumbra)
	cristal.material_override = _encendido if alumbra >= 1.0 else _a_medias
