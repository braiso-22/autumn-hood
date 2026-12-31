class_name Presentacion
extends Resource
## Lo que se enseña de un minijuego antes de jugarlo: su nombre, un vídeo corto de una partida y cómo se juega.

@export var nombre := ""
## Se graba con fuentes/videos/grabar.sh.
@export var video: VideoStream
## Una frase corta cada una.
@export var instrucciones: Array[String] = []
## Las que cambian si se juega en solitario. Vacío si no se puede.
@export var en_solitario: Array[String] = []
