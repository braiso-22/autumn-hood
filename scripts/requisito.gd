class_name Requisito
extends Node
## Mira si el personaje lleva algo, o si lo ha conseguido alguna vez: la llave de una puerta, o lo que haga falta para seguir.
## Cuándo se comprueba y lo que pasa en cada caso se decide conectando sus señales en la escena.

signal se_cumple
signal no_se_cumple

@export var objeto: Objeto
@export_range(1, 99) var cuantos := 1
## Cuentan todos los que haya conseguido, y no solo los que lleve encima.
@export var aunque_ya_no_los_lleve := false
@export var jugador: Jugador


func comprobar() -> void:
	var mochila := jugador.mochila
	var hay := mochila.conseguidos(objeto) if aunque_ya_no_los_lleve else mochila.cuantos(objeto)
	if hay >= cuantos:
		se_cumple.emit()
	else:
		no_se_cumple.emit()
