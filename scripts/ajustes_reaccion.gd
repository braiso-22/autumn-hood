class_name AjustesReaccion
extends Resource
## Lo que hace una cosa concreta al patearla: cómo suena, cuánto se mueve y cuánto hace temblar lo de alrededor. Una piedra no se mueve nada.

@export_group("Sonido")
@export var sonido_flojo: AudioStream
@export var sonido_fuerte: AudioStream
## Lo que se le oye cuando tiembla por culpa de otro. Vacío si no suena.
@export var sonido_al_temblar: AudioStream
@export_range(-40.0, 6.0, 0.5, "suffix:dB") var volumen := 0.0
## Lo que cambia el tono de una vez a otra, hacia arriba o hacia abajo.
@export_range(0.0, 0.5, 0.01) var variacion_de_tono := 0.05
@export_group("Movimiento")
## Lo que se inclina con un castañazo.
@export_range(0.0, 15.0, 0.1, "radians_as_degrees") var inclinacion := 0.0
## Lo que salta con un castañazo.
@export_range(0.0, 0.5, 0.005, "suffix:m") var salto := 0.0
## Hasta dónde se separa lo que va suelto con un castañazo, y hacia qué lado.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var bote_de_lo_suelto := Vector3.ZERO
## La parte de todo eso que se mueve con una patada floja.
@export_range(0.0, 1.0, 0.01) var parte_floja := 0.3
## Lo rápido que va y viene.
@export_range(1.0, 60.0, 0.5) var temblor := 40.0
## Lo pronto que se calma.
@export_range(0.5, 20.0, 0.1) var calma := 5.0
@export_group("Retumbo", "retumbo_")
## Lo que hace temblar la casa un castañazo: 0 es nada y 1, lo que más.
@export_range(0.0, 1.0, 0.01) var retumbo_fuerza := 0.0
@export_range(0.0, 3.0, 0.05, "suffix:s") var retumbo_segundos := 0.0
