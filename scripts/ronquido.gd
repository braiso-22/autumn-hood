class_name Ronquido
extends AudioStreamPlayer3D
## Suena una vez en cada respiración mientras dure la animación de dormir, y se apaga suave en cuanto se despierta.

@export var animacion: AnimationPlayer
@export var dormido := &"dormido"
## Parte de la animación en la que suelta el aire.
@export_range(0.0, 1.0, 0.01) var al_soltar_el_aire := 0.75
## Lo que tarda en callarse si se despierta a medio ronquido.
@export_range(0.01, 2.0, 0.01, "suffix:s") var al_callarse := 0.25

var _antes := 0.0

@onready var _volumen := volume_db


func _process(delta: float) -> void:
	if animacion.current_animation != dormido:
		_callarse(delta)
		return
	volume_db = _volumen
	var ahora := animacion.current_animation_position / animacion.current_animation_length
	if fposmod(ahora - al_soltar_el_aire, 1.0) < fposmod(_antes - al_soltar_el_aire, 1.0):
		play()
	_antes = ahora


func _callarse(delta: float) -> void:
	_antes = 0.0
	if not playing:
		return
	volume_db -= 40.0 * delta / al_callarse
	if volume_db < _volumen - 40.0:
		stop()
