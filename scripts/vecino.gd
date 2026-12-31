class_name Vecino
extends Node3D
## Alguien del pueblo con quien se puede hablar. Mira hacia su +Z. Quién es lo dice su ficha, y el modelo se le pone dentro.

## Le hablan.
signal abordado(vecino: Vecino)

@export var ficha: Ficha
## Desde dónde se le ve mientras se habla con él.
@export var plano: Marker3D

var _conversacion: Conversacion


## Siempre la misma, para que se acuerde de lo que ya se ha hablado.
func conversar(memoria: Memoria) -> Conversacion:
	if _conversacion == null:
		_conversacion = Conversacion.new(ficha, memoria)
	return _conversacion


func abordar() -> void:
	abordado.emit(self)
