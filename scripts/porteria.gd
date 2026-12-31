class_name Porteria
extends Area3D
## El hueco entre dos piedras. Es gol si una pelota o una bellota lo cruza de un lado al otro; si asoma y vuelve por donde ha venido, no.
## Se cruza a lo largo de su eje Z, en cualquiera de los dos sentidos.

signal gol

## Si solo vale de delante hacia atrás. Delante es su +Z.
@export var solo_de_frente := false

## El lado por el que ha entrado cada uno de los que están dentro: 1 o -1.
var _entradas: Dictionary[RigidBody3D, float] = {}


func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)


func _al_entrar(cuerpo: Node3D) -> void:
	var suelto := cuerpo as RigidBody3D
	if suelto == null:
		return
	# Por hacia dónde va y no por dónde está: de un castañazo, cuando llega el aviso ya ha pasado del medio.
	_entradas[suelto] = 1.0 if (suelto.linear_velocity * global_basis).z < 0.0 else -1.0


func _al_salir(cuerpo: Node3D) -> void:
	var suelto := cuerpo as RigidBody3D
	if suelto == null:
		return
	var entrada := _entradas[suelto]
	_entradas.erase(suelto)
	# La que se encoge dentro también sale al desaparecer, pero está parada.
	if suelto.freeze or (solo_de_frente and entrada < 0.0):
		return
	var salida := -1.0 if to_local(suelto.global_position).z < 0.0 else 1.0
	if salida != entrada:
		gol.emit()
