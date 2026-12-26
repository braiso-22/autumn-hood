class_name AjustesSacudida
extends Resource
## Números de lo que hace un árbol al patearlo, para ajustarlos probando el juego sin tocar código.

@export_group("Copa")
## Lo que se inclina con una patada floja. La calma le quita como un tercio.
@export_range(0.0, 30.0, 0.1, "radians_as_degrees") var inclinacion_floja := deg_to_rad(2.5)
## Lo que se inclina con un castañazo.
@export_range(0.0, 30.0, 0.1, "radians_as_degrees") var inclinacion_fuerte := deg_to_rad(9.0)
## Lo rápido que va y viene.
@export_range(1.0, 40.0, 0.5) var temblor := 13.0
## Lo pronto que se calma.
@export_range(0.1, 20.0, 0.1) var calma := 2.6
@export_group("Hojas")
## Cuántas caen, al azar: mínimo y máximo.
@export var hojas_floja := Vector2i(3, 4)
@export var hojas_fuerte := Vector2i(40, 55)
## De qué parte de la copa caen, contando desde abajo.
@export_range(0.0, 1.0, 0.05) var franja := 0.4
@export_group("Sonido")
## Tono del golpe en la madera: 1 es el original, y con menos suena más grave.
@export_range(0.3, 3.0, 0.01) var tono_flojo := 1.2
@export_range(0.3, 3.0, 0.01) var tono_fuerte := 0.85
## Lo que cambia el tono de una patada a otra, hacia arriba o hacia abajo.
@export_range(0.0, 0.5, 0.01) var variacion_de_tono := 0.08
## Lo que baja todo el sonido con una patada floja.
@export_range(-40.0, 0.0, 0.5, "suffix:dB") var volumen_flojo := -7.0
