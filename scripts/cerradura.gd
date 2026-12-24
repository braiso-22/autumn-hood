class_name Cerradura
extends Node
## Cuelga de un interactuable, como el pomo de una puerta, y al usarlo mira si el personaje lleva la llave.
## Lo que pasa en cada caso se decide conectando sus señales en la escena.

signal abierta
signal cerrada

@export var llave: Objeto
@export var jugador: Jugador


func probar() -> void:
	if jugador.mochila.tiene(llave):
		abierta.emit()
	else:
		cerrada.emit()
