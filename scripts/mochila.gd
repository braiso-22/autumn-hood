class_name Mochila
extends RefCounted
## Lo que lleva el personaje. No sabe nada de nodos ni de pantallas.

## Lo que se repite está varias veces.
var _todo: Array[Objeto] = []
## Cuántas veces ha conseguido cada cosa, aunque ya no le quede.
var _conseguidos: Dictionary[Objeto, int] = {}


func guardar(objeto: Objeto) -> void:
	_todo.append(objeto)
	_conseguidos[objeto] = conseguidos(objeto) + 1


## Los que ha quitado de verdad, que pueden ser menos de los que se piden.
func quitar(objeto: Objeto, cuantos_como_mucho: int) -> int:
	var quitados := mini(cuantos_como_mucho, cuantos(objeto))
	for i in quitados:
		_todo.erase(objeto)
	return quitados


func conoce(objeto: Objeto) -> bool:
	return conseguidos(objeto) > 0


## Los que ha guardado en total. Si pierde uno y lo vuelve a coger, cuenta otra vez.
func conseguidos(objeto: Objeto) -> int:
	return _conseguidos.get(objeto, 0)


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
