class_name Cara
extends Node
## Gesto de un castañito. La forma de los ojos es el recorte de la máscara, así que hay dos máscaras y se enseña una.

## Furioso es enfadado y con los ojos rojos.
enum Gesto { CONTENTO, ENFADADO, FURIOSO }

@export var gesto := Gesto.ENFADADO: set = poner
@export var enfadada: MeshInstance3D
@export var contenta: MeshInstance3D
@export var ojos: MeshInstance3D
@export var ojos_rojos: Material

@onready var _ojos_de_siempre := ojos.material_override


func _ready() -> void:
	_pintar()


func poner(nuevo: Gesto) -> void:
	if nuevo == gesto:
		return
	gesto = nuevo
	if is_node_ready():
		_pintar()


func _pintar() -> void:
	contenta.visible = gesto == Gesto.CONTENTO
	enfadada.visible = gesto != Gesto.CONTENTO
	ojos.material_override = ojos_rojos if gesto == Gesto.FURIOSO else _ojos_de_siempre
