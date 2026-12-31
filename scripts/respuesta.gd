class_name Respuesta
extends Resource
## Algo que un vecino sabe contestar, y cómo se le pregunta.

@export var pregunta := ""
@export var dialogo: Dialogo
## Lo que hay que saber ya para que la dé. Vacío si la da siempre.
@export var hace_falta: Array[Memoria.Hecho] = []
## Cuando ya se sabe todo esto, deja de darla, porque hay otra mejor. Vacío si vale siempre.
@export var ya_no_si: Array[Memoria.Hecho] = []
## Lo que se aprende con ella.
@export var se_aprende: Array[Memoria.Hecho] = []
## Con ella se acaba la conversación.
@export var se_despide := false
