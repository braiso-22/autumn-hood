class_name Mochila
extends RefCounted
## Lo que lleva el personaje. No sabe nada de nodos ni de pantallas.

var _objetos: Array[Objeto] = []


func guardar(objeto: Objeto) -> void:
	_objetos.append(objeto)


func tiene(objeto: Objeto) -> bool:
	return objeto in _objetos
