class_name MusicaDePelea
extends AudioStreamPlayer
## La música de la pelea con el gigante: un trozo por ronda, cada uno más rápido. Cambia al acabar el compás, que de eso se encarga Godot.
## Solo escucha a la pelea. Qué música suena lo dicen los ajustes del camino.

@export var combate: Combate
## Lo que tarda en irse cuando acaba.
@export_range(0.1, 10.0, 0.1, "suffix:s") var al_apagarse := 1.5

var _ronda := 0
var _paso: Tween

## El que tenga en la escena.
@onready var _volumen := volume_linear


func empezar() -> void:
	if _paso:
		_paso.kill()
	stream = combate.ajustes().musica
	volume_linear = _volumen
	_ronda = 0
	play()


## Se acelera con la última vida de cada ronda. La última de todas no trae otra.
func seguir(quedan: int, total: int, por_ronda: int) -> void:
	@warning_ignore("integer_division")
	var ronda := (total - quedan) / por_ronda
	if not playing or quedan == 0 or ronda == _ronda:
		return
	_ronda = ronda
	(get_stream_playback() as AudioStreamPlaybackInteractive).switch_to_clip(ronda)


func apagar() -> void:
	_paso = create_tween()
	_paso.tween_property(self, ^"volume_linear", 0.0, al_apagarse)
	_paso.tween_callback(stop)
