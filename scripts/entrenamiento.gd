class_name Entrenamiento
extends Node
## Sabe en qué campos se ha marcado ya.

## Se ha marcado en todos. Una sola vez.
signal completado

@export var campos: Array[CampoDeTiro] = []

var _faltan: Array[CampoDeTiro] = []


func _ready() -> void:
	_faltan = campos.duplicate()
	for campo in campos:
		campo.gol.connect(_al_marcar.bind(campo))


func _al_marcar(campo: CampoDeTiro) -> void:
	if not campo in _faltan:
		return
	_faltan.erase(campo)
	if _faltan.is_empty():
		completado.emit()
