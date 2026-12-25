class_name Porteria
extends Area3D
## El hueco entre dos piedras. Es gol si la pelota lo cruza de un lado al otro; si asoma y vuelve por donde ha venido, no.
## Se cruza a lo largo de su eje Z, en cualquiera de los dos sentidos.

signal gol

## El lado por el que ha entrado: 1 o -1.
var _entrada := 0.0


func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)


func _al_entrar(cuerpo: Node3D) -> void:
	var pelota := cuerpo as Pelota
	if pelota == null:
		return
	# Por hacia dónde va y no por dónde está: de un castañazo, cuando llega el aviso ya ha pasado del medio.
	_entrada = 1.0 if (pelota.linear_velocity * global_basis).z < 0.0 else -1.0


func _al_salir(cuerpo: Node3D) -> void:
	if not cuerpo is Pelota:
		return
	var salida := -1.0 if to_local(cuerpo.global_position).z < 0.0 else 1.0
	if salida != _entrada:
		gol.emit()
