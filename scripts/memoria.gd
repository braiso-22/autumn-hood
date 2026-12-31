class_name Memoria
extends RefCounted
## Lo que el personaje ya sabe. Va con él de una zona a otra, como la mochila. No sabe nada de nodos ni de pantallas.

## Los nuevos van al final, porque las escenas guardan el número.
enum Hecho {
	## El final del camino está tan oscuro que sin luz no se puede seguir.
	LO_OSCURO,
	## Ha marcado en los tres campos de entrenamiento.
	ENTRENADO,
	## Clotilde vio a dos tipos que no le quitaban ojo a Norma.
	VIO_CLOTILDE,
	## Tita vio a dos tipos cargar un saco que pataleaba.
	VIO_TITA,
	## Con el farol del cruce encendido, se ve que las cáscaras suben hacia el bosque oscuro.
	FAROL_DEL_CRUCE,
	## Le ha bajado la cometa a Tita.
	COMETA_BAJADA,
}

var _hechos: Array[Hecho] = []


func apuntar(hecho: Hecho) -> void:
	if not sabe(hecho):
		_hechos.append(hecho)


func sabe(hecho: Hecho) -> bool:
	return hecho in _hechos
