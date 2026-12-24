class_name Memoria
extends RefCounted
## Lo que el personaje ya sabe. Va con él de una zona a otra, como la mochila. No sabe nada de nodos ni de pantallas.

## Los nuevos van al final, porque las escenas guardan el número.
enum Hecho {
	## El final del camino está tan oscuro que sin luz no se puede seguir.
	LO_OSCURO,
}

var _hechos: Array[Hecho] = []


func apuntar(hecho: Hecho) -> void:
	if not sabe(hecho):
		_hechos.append(hecho)


func sabe(hecho: Hecho) -> bool:
	return hecho in _hechos
