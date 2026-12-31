class_name Interactuable
extends Area3D
## Algo del mundo que se puede usar con la acción principal: un objeto o un vecino.
## Su forma de choque marca desde dónde. Lo que pasa al usarlo se decide conectando «usado» en la escena.

signal usado

const GRUPO := &"interactuables"

## Apagado no destella ni se puede usar. Se enciende conectando a «encender» lo que tenga que pasar antes.
@export var encendido := true
## Sin él, a mano solo sale la tecla. Para lo que ya lleva otra marca encima.
@export var con_destello := true
## Dónde brilla el destello, respecto a este nodo.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var sitio_del_aviso := Vector3(0.0, 1.4, 0.0)
## Blanco en lo que se acciona; lo que se coge usa escenas/recogible.tscn, que lo pone amarillo.
@export var color_del_destello := Color.WHITE
## Distancia a la que ya se ve el destello, más suave, como pista. A cero, solo se ve al tenerlo a mano.
@export_range(0.0, 30.0, 0.1, "suffix:m") var se_ve_desde := 0.0
## Mientras se vea, su destello sale antes que el de los demás, salvo el de lo que se tenga a mano.
@export var destaca := false


func _ready() -> void:
	add_to_group(GRUPO)


func encender() -> void:
	encendido = true


func apagar() -> void:
	encendido = false


func usar() -> void:
	usado.emit()


func punto_del_aviso() -> Vector3:
	return to_global(sitio_del_aviso)


## De 0, no se ve, a 1, tan cerca como se pueda. No cuenta si está a mano o no.
func se_ve(desde: Vector3) -> float:
	if not encendido or se_ve_desde <= 0.0:
		return 0.0
	# Aparece poco a poco en el último tercio de la distancia.
	return smoothstep(se_ve_desde, se_ve_desde * 0.66, global_position.distance_to(desde))
