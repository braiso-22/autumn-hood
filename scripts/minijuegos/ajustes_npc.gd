class_name AjustesNpc
extends Resource
## Lo bien que juega un NPC, para ajustarlo probando el juego sin tocar código. Hay uno por nivel.

@export var nombre := ""
## Cada cuánto vuelve a mirar lo que pasa y decide qué hace.
@export_range(0.02, 2.0, 0.01, "suffix:s") var reaccion := 0.25
## Lo que se puede desviar al apuntar, hacia cada lado.
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var desvio := deg_to_rad(10.0)
## Lo alineado que tiene que estar para patear: con más, patea antes y peor.
@export_range(1.0, 90.0, 1.0, "radians_as_degrees") var tolerancia := deg_to_rad(22.0)
## Lo rápido que anda: 1 es todo lo que se puede.
@export_range(0.3, 1.0, 0.01) var ganas := 1.0
## Mientras le quede menos aguante que esto, no esprinta. Con más de 1 no esprinta nunca.
@export_range(0.0, 1.1, 0.01) var guarda_aguante := 0.35
## Entre una patada y la siguiente: mínimo y máximo, en segundos.
@export var descanso := Vector2(0.3, 0.6)
## Lo que aguanta buscando el sitio bueno antes de patear como sea.
@export_range(0.1, 10.0, 0.1, "suffix:s") var paciencia := 1.6
## Lo que aporrea la patada cuando lo congelan, en pulsaciones por segundo.
@export_range(0.0, 10.0, 0.1) var forcejeo := 2.5
@export_group("Con las bombas")
## Las veces, de cada una, que ve venir una bomba y se aparta.
@export_range(0.0, 1.0, 0.01) var esquiva := 0.5
## Lo mismo con cada una de las que caen en la lluvia de bombas.
@export_range(0.0, 1.0, 0.01) var ve_caer := 0.85
## Las veces, de cada una, que al tener a un rival al lado le da una patada.
@export_range(0.0, 1.0, 0.01) var malas_pulgas := 0.4
