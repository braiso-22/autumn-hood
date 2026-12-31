class_name Ficha
extends Resource
## Lo que hace distinto a cada vecino al hablar con él: cómo se llama y lo que sabe contestar.

@export var nombre := ""
@export var saludo: Dialogo
## El saludo de las demás veces.
@export var al_volver: Dialogo
## Las primeras son las que antes se proponen.
@export var respuestas: Array[Respuesta] = []


## Aún se aprende algo hablando con él, aunque antes haya que hacerle un favor. Lo que se aprende hablando siempre hace falta para avanzar.
func hace_falta_para_avanzar(memoria: Memoria) -> bool:
	return respuestas.any(func(r: Respuesta) -> bool: return not r.se_aprende.all(memoria.sabe))
