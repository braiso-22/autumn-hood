class_name Cabizbajo
extends SkeletonModifier3D
## Agacha la cabeza y deja caer los hombros mientras el personaje está cansado, y la cabeza le sube y le baja al jadear.
## Va por encima de la animación que haya, así que vale igual andando que parado.

## Suelta el aire: la cabeza empieza a bajar.
signal jadea

## Al importar el modelo, el hueso cambia de nombre porque hay una malla que se llama igual.
const CABEZA := &"cabeza_2"
const TORSO := &"torso"
## Parte del jadeo en la que la cabeza está arriba del todo y empieza a bajar.
const ARRIBA := 0.75

@export var jugador: Jugador
## Lo que inclina la cabeza, además de los hombros.
@export_range(0.0, 90.0, 0.5, "radians_as_degrees") var cabeza := deg_to_rad(36.0)
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var hombros := deg_to_rad(12.0)
## Lo que suben y bajan con cada jadeo, a partir de su inclinación.
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var jadeo_de_la_cabeza := deg_to_rad(12.0)
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var jadeo_de_los_hombros := deg_to_rad(6.0)
## Lo que dura un jadeo, de arriba abajo y vuelta.
@export_range(0.1, 5.0, 0.05, "suffix:s") var ritmo := 0.9
@export_range(0.01, 3.0, 0.01, "suffix:s") var al_agacharse := 0.4
@export_range(0.01, 3.0, 0.01, "suffix:s") var al_levantarse := 0.7

## De 0, erguido, a 1, cabizbajo.
var _cuanto := 0.0
## Por dónde va el jadeo, de 0 a 1.
var _respiracion := ARRIBA


func _process_modification_with_delta(delta: float) -> void:
	# El esqueleto se mueve ya antes de que el personaje esté listo.
	if not jugador.is_node_ready():
		return
	if jugador.aguante.cansado():
		_cuanto = move_toward(_cuanto, 1.0, delta / al_agacharse)
	else:
		_cuanto = move_toward(_cuanto, 0.0, delta / al_levantarse)
	if is_zero_approx(_cuanto):
		_respiracion = ARRIBA
		return
	_respirar(delta)
	var suave := smoothstep(0.0, 1.0, _cuanto)
	var jadeo := sin(_respiracion * TAU)
	# Primero los hombros, que arrastran la cabeza.
	inclinar(get_skeleton(), TORSO, (hombros + jadeo_de_los_hombros * jadeo) * suave)
	inclinar(get_skeleton(), CABEZA, (cabeza + jadeo_de_la_cabeza * jadeo) * suave)


## Empieza cada vez soltando el aire. Mientras se endereza ya no jadea, aunque la cabeza acabe el vaivén.
func _respirar(delta: float) -> void:
	var antes := fposmod(_respiracion - ARRIBA, 1.0)
	_respiracion = fposmod(_respiracion + delta / ritmo, 1.0)
	var ahora := fposmod(_respiracion - ARRIBA, 1.0)
	var acaba_de_empezar := is_zero_approx(antes) or ahora < antes
	if acaba_de_empezar and jugador.aguante.cansado():
		jadea.emit()


## Hacia delante, según mira el personaje.
static func inclinar(esqueleto: Skeleton3D, hueso: StringName, angulo: float) -> void:
	var cual := esqueleto.find_bone(hueso)
	var pose := esqueleto.get_bone_global_pose(cual)
	pose.basis = Basis(Vector3.RIGHT, angulo) * pose.basis
	esqueleto.set_bone_global_pose(cual, pose)
