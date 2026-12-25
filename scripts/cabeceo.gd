class_name Cabeceo
extends SkeletonModifier3D
## Mueve la cabeza al ritmo de la música mientras suena, por encima de la animación que haya: vale igual andando que parado.
## Cuándo empieza y cuándo para se decide conectando señales en la escena.

## Lo que baja la cabeza con cada golpe.
@export_range(0.0, 60.0, 0.5, "radians_as_degrees") var cabeza := deg_to_rad(26.0)
@export_range(0.0, 30.0, 0.5, "radians_as_degrees") var hombros := deg_to_rad(5.0)
## Lo que tarda en cada golpe. Es el de la música del bicho, en fuentes/sonidos/gol.py.
@export_range(0.1, 3.0, 0.0001, "suffix:s") var golpe := 0.4667
@export_range(0.01, 3.0, 0.01, "suffix:s") var al_empezar := 0.25
@export_range(0.01, 3.0, 0.01, "suffix:s") var al_parar := 0.5

## Las músicas que suenan: puede empezar una antes de que acabe la otra.
var _sonando := 0
## De 0, sin moverla, a 1.
var _cuanto := 0.0
var _tiempo := 0.0


## Hay que llamarla justo en el primer golpe.
func empezar() -> void:
	_sonando += 1
	_tiempo = 0.0


func parar() -> void:
	_sonando = maxi(_sonando - 1, 0)


func _process_modification_with_delta(delta: float) -> void:
	_cuanto = move_toward(_cuanto, 1.0, delta / al_empezar) if _sonando > 0 else move_toward(_cuanto, 0.0, delta / al_parar)
	if is_zero_approx(_cuanto):
		return
	# Abajo del todo justo en el golpe, y arriba a medio camino del siguiente.
	var abajo := pow(cos(PI * _tiempo / golpe), 2.0) * smoothstep(0.0, 1.0, _cuanto)
	Cabizbajo.inclinar(get_skeleton(), Cabizbajo.TORSO, hombros * abajo)
	Cabizbajo.inclinar(get_skeleton(), Cabizbajo.CABEZA, cabeza * abajo)
	_tiempo += delta
