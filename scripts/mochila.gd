class_name Mochila
extends RefCounted
## Lo que lleva el personaje. No sabe nada de nodos ni de pantallas.

## Lo que se repite está varias veces.
var _todo: Array[Objeto] = []


func guardar(objeto: Objeto) -> void:
	_todo.append(objeto)


func tiene(objeto: Objeto) -> bool:
	return objeto in _todo


## Cada cosa una sola vez, en el orden en que se encontró.
func objetos() -> Array[Objeto]:
	var distintos: Array[Objeto] = []
	for objeto in _todo:
		if not objeto in distintos:
			distintos.append(objeto)
	return distintos


func cuantos(objeto: Objeto) -> int:
	return _todo.count(objeto)
