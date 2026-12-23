class_name Castanazo
extends AudioStreamPlayer3D
## El castañazo: congela el juego un instante y, si la patada es fuerte, suena.

## El juego no se para del todo, para que nadie divida entre cero.
const CASI_PARADO := 0.02

@export var ajustes: AjustesPatada


func sonar(fuerza: float) -> void:
	if fuerza >= ajustes.fuerza_minima_para_sonar:
		pitch_scale = randf_range(0.96, 1.04)
		play()
	_congelar(ajustes.congelacion * fuerza)


func _congelar(segundos: float) -> void:
	if segundos <= 0.0:
		return
	Engine.time_scale = CASI_PARADO
	await get_tree().create_timer(segundos, true, false, true).timeout
	Engine.time_scale = 1.0
