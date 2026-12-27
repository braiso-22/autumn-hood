class_name AjustesVibracion
extends Resource
## Lo que vibra el mando con cada cosa, para ajustarlo probando el juego sin tocar código.
## En todas, primero la fuerza, de 0 a 1, y después lo que dura, en segundos.

@export_group("Al golpear")
@export var patada := Vector2(0.25, 0.1)
@export var castanazo := Vector2(0.6, 0.2)
@export_group("Al recibir")
@export var derribo := Vector2(0.7, 0.3)
## La del temblor más fuerte. Con los demás, en proporción.
@export var temblor := Vector2(0.7, 0.3)
## La que deja sin aguante, en los minijuegos.
@export var patada_recibida := Vector2(0.5, 0.2)
@export_group("Explosión", "explosion_")
@export var explosion_al_lado := Vector2(1.0, 0.5)
## Hasta esta distancia se siente entera.
@export_range(0.0, 10.0, 0.1, "suffix:m") var explosion_entera := 1.5
## Desde esta ya no se siente. Antes va a menos deprisa.
@export_range(0.5, 40.0, 0.5, "suffix:m") var explosion_alcance := 8.0
@export_group("Minijuegos")
@export var tanto := Vector2(0.7, 0.25)
