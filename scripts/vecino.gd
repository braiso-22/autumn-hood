class_name Vecino
extends Node3D
## Alguien del pueblo con quien se puede hablar. Mira hacia su +Z. Quién es lo dice su ficha, y el modelo se le pone dentro.

## Le hablan.
signal abordado(vecino: Vecino)

const GRUPO := &"vecinos"

@export var ficha: Ficha
## Desde dónde se le ve mientras se habla con él.
@export var plano: Marker3D
@export var interactuable: Interactuable

var _conversacion: Conversacion


func _enter_tree() -> void:
	add_to_group(GRUPO)


## Siempre la misma, para que se acuerde de lo que ya se ha hablado.
func conversar(memoria: Memoria) -> Conversacion:
	if _conversacion == null:
		_conversacion = Conversacion.new(ficha, memoria)
	return _conversacion


## Encima de la cabeza, donde también sale la tecla al acercarse.
func punto_de_la_marca() -> Vector3:
	return interactuable.punto_del_aviso()


func abordar() -> void:
	abordado.emit(self)
