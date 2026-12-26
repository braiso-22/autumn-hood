class_name Teclas
extends RefCounted
## Regla de las teclas que se pueden cambiar, o de los botones del mando: cada acción tiene siempre una. Varias pueden llevar la misma, y se
## sabe cuáles.
## No sabe nada de nodos, del InputMap ni del disco.

var _de_serie: Dictionary[StringName, InputEvent]
var _puestas: Dictionary[StringName, InputEvent]


func _init(de_serie: Dictionary[StringName, InputEvent]) -> void:
	_de_serie = de_serie
	restaurar()


func acciones() -> Array[StringName]:
	return _puestas.keys()


func de(accion: StringName) -> InputEvent:
	return _puestas[accion]


func poner(accion: StringName, tecla: InputEvent) -> void:
	_puestas[accion] = tecla


## Si alguna otra acción lleva la misma.
func repetida(accion: StringName) -> bool:
	return acciones().any(func(otra: StringName) -> bool: return otra != accion and _puestas[otra].is_match(_puestas[accion]))


## Las de serie. Con `salvo`, las que traiga van por encima.
func restaurar(salvo: Dictionary[StringName, InputEvent] = {}) -> void:
	_puestas = _de_serie.duplicate()
	_puestas.merge(salvo, true)
