class_name Juego
extends Node3D
## Un minijuego: su campo y sus reglas. Dice cuándo alguien se lleva un punto; de contarlos, del reloj y de las pantallas se encarga el encuentro.

## Quién se lo ha ganado, o null si no ha sido nadie, y lo que se cuenta.
signal punto(bando: int, autor: Concursante, noticia: String)
## Ha pasado algo que no es un punto, pero ha cambiado el marcador o quién sigue jugando. La noticia puede ir vacía.
signal novedad(noticia: String)

@export var ajustes_de_la_patada: AjustesPatada
## Cómo se mueven todos. Vacío si se mueven como siempre.
@export var ajustes_del_jugador: AjustesJugador
## Con sus dos partes, la tranquila y la rápida. Vacía si suena la de siempre.
@export var musica: AudioStreamInteractive
## Tras cada punto se para, se celebra y se vuelve a colocar todo el mundo.
@export var saca_tras_el_punto := false
## Lo que se ve al preparar la partida, por el suelo.
@export var vista_general := Rect2(-12, -7, 24, 14)

var concursantes: Array[Concursante] = []

var _en_marcha := false


func preparar(quienes: Array[Concursante], nivel: AjustesNpc) -> void:
	concursantes = quienes
	for cada in concursantes:
		if not cada.datos.es_persona():
			cada.cerebro = _nuevo_cerebro(cada, nivel)


## Con cómo se cuenta y quién gana. Los concursantes ya están.
func nuevo_marcador(bandos: int) -> Marcador:
	return Marcador.new(bandos)


## Si no va a tiempo, cuándo se pone la cosa seria.
func apremia() -> bool:
	return false


## Todos a su sitio, quietos hasta que empiece.
func colocar() -> void:
	pass


func empezar() -> void:
	_en_marcha = true
	for cada in concursantes:
		cada.jugador.liberar()


## Los NPC se paran. Las personas pueden seguir andando.
func parar() -> void:
	_en_marcha = false
	for cada in concursantes:
		if cada.cerebro:
			cada.cerebro.parar()


## Lo que la cámara no puede perder de vista, además de los personajes.
func a_la_vista() -> Array[Node3D]:
	return []


func _physics_process(delta: float) -> void:
	if not _en_marcha:
		return
	for cada in concursantes:
		if cada.cerebro:
			cada.cerebro.avanzar(delta)


func _nuevo_cerebro(_quien: Concursante, _nivel: AjustesNpc) -> Cerebro:
	return null


func _poner(quien: Concursante, donde: Vector2, mirando: Vector2) -> void:
	var hacia := mirando - donde
	quien.jugador.colocar(Vector3(donde.x, 0.0, donde.y), atan2(hacia.x, hacia.y))
	quien.jugador.ocupar()
