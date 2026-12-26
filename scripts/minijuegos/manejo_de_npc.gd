class_name ManejoDeNpc
extends Manejo
## Lo lleva el juego: su cerebro apunta aquí lo que quiere hacer.

var hacia := Vector2.ZERO
var corre := false


func rumbo() -> Vector2:
	return hacia


func mantiene_correr() -> bool:
	return corre
