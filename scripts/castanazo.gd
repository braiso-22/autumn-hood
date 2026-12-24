class_name Castanazo
extends AudioStreamPlayer3D
## El castañazo: congela el juego un instante y, si la patada es fuerte, suena.

## El juego no se para del todo, para que nadie divida entre cero.
const CASI_PARADO := 0.02

@export var ajustes: AjustesPatada


func sonar(fuerza: float) -> void:
	if ajustes.es_castanazo(fuerza):
		pitch_scale = 2.0 ** (randf_range(0.0, ajustes.variacion_de_tono) / 12.0)
		play()
	_congelar(ajustes.congelacion * fuerza)


func _congelar(segundos: float) -> void:
	if segundos <= 0.0:
		return
	Engine.time_scale = CASI_PARADO
	await get_tree().create_timer(segundos, true, false, true).timeout
	Engine.time_scale = 1.0
