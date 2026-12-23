class_name Alcance
extends Area3D
## Lo que el personaje tiene a mano.


## Null si no hay nada.
func mas_cercano() -> Interactuable:
	var elegido: Interactuable = null
	for area in get_overlapping_areas():
		var candidato := area as Interactuable
		if candidato and candidato.encendido and (elegido == null or _distancia(candidato) < _distancia(elegido)):
			elegido = candidato
	return elegido


func _distancia(objeto: Interactuable) -> float:
	return global_position.distance_squared_to(objeto.global_position)
