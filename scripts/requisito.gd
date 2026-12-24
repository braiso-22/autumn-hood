class_name Requisito
extends Node
## Mira si el personaje lleva algo: la llave de una puerta, o lo que haga falta para seguir.
## Cuándo se comprueba y lo que pasa en cada caso se decide conectando sus señales en la escena.

signal se_cumple
signal no_se_cumple

@export var objeto: Objeto
@export var jugador: Jugador


func comprobar() -> void:
	if jugador.mochila.tiene(objeto):
		se_cumple.emit()
	else:
		no_se_cumple.emit()
