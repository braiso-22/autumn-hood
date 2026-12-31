class_name Festejo
extends Node3D
## Los castañitos celebran un gol saltando desde los arbustos, y uno baila en la portería y se va de un salto. Lo que hacen y cuándo
## está en la animación.
## Son parte del decorado: ni se les puede pegar ni se quedan.

const CELEBRAR := &"celebrar"

@export var animacion: AnimationPlayer
@export var tanto: AudioStreamPlayer3D
## Lo que regalan.
@export var regalo: PackedScene
## De donde sale. Siempre por encima del suelo, porque lo busca hacia abajo.
@export var lanzador: Node3D
## Hacia donde lo lanza.
@export var hacia: Node3D

var _con_regalo := false

@onready var _jugador: Jugador = get_tree().get_first_node_in_group(Jugador.GRUPO)


func _ready() -> void:
	hide()


## Si marcan otro mientras celebran, siguen a lo suyo.
func celebrar(con_regalo: bool) -> void:
	tanto.play()
	if animacion.is_playing():
		return
	_con_regalo = con_regalo
	show()
	animacion.play(CELEBRAR)
	await animacion.animation_finished
	hide()


## La animación decide cuándo.
func lanzar() -> void:
	if _con_regalo:
		Escondido.soltar(regalo, lanzador, get_parent(), _jugador, hacia.global_position - lanzador.global_position)
