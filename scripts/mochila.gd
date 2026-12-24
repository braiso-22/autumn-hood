class_name Mochila
extends RefCounted
## Lo que lleva el personaje. No sabe nada de nodos ni de pantallas.

## Lo que se repite está varias veces.
var _todo: Array[Objeto] = []
## Lo que ha llevado alguna vez, aunque ya no le quede.
var _conocidos: Array[Objeto] = []


func guardar(objeto: Objeto) -> void:
	_todo.append(objeto)
	if not conoce(objeto):
		_conocidos.append(objeto)


## Los que ha quitado de verdad, que pueden ser menos de los que se piden.
func quitar(objeto: Objeto, cuantos_como_mucho: int) -> int:
	var quitados := mini(cuantos_como_mucho, cuantos(objeto))
	for i in quitados:
		_todo.erase(objeto)
	return quitados


func conoce(objeto: Objeto) -> bool:
	return objeto in _conocidos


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
