class_name Ficha
extends Resource
## Lo que hace distinto a cada vecino al hablar con él: cómo se llama y lo que sabe contestar.

@export var nombre := ""
@export var saludo: Dialogo
## El saludo de las demás veces.
@export var al_volver: Dialogo
## Lo que dice cuando lo que se le pregunta no se parece a nada de lo que sabe.
@export var no_entiende: Dialogo
## Las primeras son las que antes se proponen a quien no escribe.
@export var respuestas: Array[Respuesta] = []
