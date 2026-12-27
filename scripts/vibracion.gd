class_name Vibracion
extends Node
## Lo que siente en las manos quien lleva al personaje: decide cuánto vibra con cada cosa. En qué mando, si hay, lo sabe su manejo.

## Las explosiones avisan a todas las que haya.
const GRUPO := &"vibracion"

@export var ajustes: AjustesVibracion
@export var jugador: Jugador
@export var patada: Patada


func _ready() -> void:
	add_to_group(GRUPO)


## Su patada ha dado a algo. La fuerza va de 0 a 1.
func golpear(fuerza: float) -> void:
	_vibrar(ajustes.castanazo if patada.ajustes.es_castanazo(fuerza) else ajustes.patada)


func caer() -> void:
	_vibrar(ajustes.derribo)


## La fuerza va de 0 a 1. Lo que retumbe después no se siente.
func temblar(fuerza: float, _segundos := 0.0) -> void:
	_vibrar(ajustes.temblor, fuerza)


func explotar(sitio: Vector3) -> void:
	var lejos := jugador.global_position.distance_to(sitio)
	var cerca := clampf(inverse_lerp(ajustes.explosion_alcance, ajustes.explosion_entera, lejos), 0.0, 1.0)
	_vibrar(ajustes.explosion_al_lado, cerca * cerca)


## Lo han dejado sin aguante.
func recibir_patada() -> void:
	_vibrar(ajustes.patada_recibida)


## Ha marcado un punto.
func celebrar() -> void:
	_vibrar(ajustes.tanto)


## Quien ya se ha quedado fuera de un minijuego no siente nada.
func _vibrar(cual: Vector2, cuanto := 1.0) -> void:
	if can_process() and cuanto > 0.0:
		jugador.manejo.vibrar(cual.x * cuanto, cual.y)
