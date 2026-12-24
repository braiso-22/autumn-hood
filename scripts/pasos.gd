class_name Pasos
extends AudioStreamPlayer3D
## Suena una pisada cada vez que un pie toca el suelo, sea de quien sea. Fuera de todo terreno suena la que tenga puesta en la escena.

const PISADAS_POR_CICLO := 2

@export var animacion: AnimationPlayer
## Animaciones en las que se pisa. En todas se pisa al empezar el ciclo y a la mitad.
@export var con_pasos: Array[StringName] = [&"andar", &"dash"]
## Por deprisa que se muevan los pies, no suena más a menudo que esto.
@export_range(0.0, 1.0, 0.01, "suffix:s") var descanso := 0.0

var _ultima := -1
var _desde_la_ultima := INF

@onready var _de_siempre := stream


func _process(delta: float) -> void:
	_desde_la_ultima += delta
	if not StringName(animacion.current_animation) in con_pasos:
		_ultima = -1
		return
	var pisada := int(animacion.current_animation_position / animacion.current_animation_length * PISADAS_POR_CICLO) % PISADAS_POR_CICLO
	if pisada != _ultima:
		_ultima = pisada
		if _desde_la_ultima < descanso:
			return
		_desde_la_ultima = 0.0
		Terreno.poner_pasos(self, _de_siempre)
		play()
