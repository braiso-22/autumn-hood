class_name RequisitoDeSaber
extends Node
## Como un Requisito, pero de lo que el personaje sabe y no de lo que lleva.
## Cuándo se comprueba y lo que pasa en cada caso se decide conectando sus señales en la escena.

signal se_cumple
signal no_se_cumple

## Hacen falta todos.
@export var hechos: Array[Memoria.Hecho] = []
@export var jugador: Jugador


func comprobar() -> void:
	if hechos.all(jugador.memoria.sabe):
		se_cumple.emit()
	else:
		no_se_cumple.emit()
