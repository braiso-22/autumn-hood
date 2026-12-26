class_name Mastil
extends Node
## Un palo clavado en el suelo que se dobla al patearlo y se balancea. Un castañazo lo deja algo torcido, y otro desde el lado contrario lo endereza.
## Solo se mueve lo que se ve; lo que choca se queda quieto.

## Por debajo de esto, en radianes, el balanceo se da por acabado.
const QUIETO := 0.0005
## Cuánto de frente tiene que ir el golpe contra lo torcido para enderezarlo: 0 es de lado y 1, justo al contrario.
const EN_CONTRA := 0.5

@export var ajustes: AjustesMastil
## De abajo arriba. El primer hueso está clavado, y los demás se reparten el doblez a partes iguales.
@export var esqueleto: Skeleton3D

## Hacia dónde se dobla la punta y cuánto, en radianes, en los ejes X y Z del esqueleto.
var _doblez := Vector2.ZERO
var _velocidad := Vector2.ZERO
## Lo doblado que va a quedar cuando se pare.
var _torcido := Vector2.ZERO


func _ready() -> void:
	set_physics_process(false)


func doblar(impulso: Vector3, fuerte: bool) -> void:
	var en_sus_ejes := esqueleto.global_basis.inverse() * impulso
	var hacia := Vector2(en_sus_ejes.x, en_sus_ejes.z).normalized()
	# Se suma a lo que ya se movía, para que una patada tras otra no dé tirones.
	_velocidad += hacia * (ajustes.doblez_fuerte if fuerte else ajustes.doblez_flojo) * ajustes.temblor
	if fuerte:
		_torcer(hacia)
	set_physics_process(true)


func _torcer(hacia: Vector2) -> void:
	if not _torcido.is_zero_approx() and _torcido.normalized().dot(hacia) < -EN_CONTRA:
		_torcido = _torcido.move_toward(Vector2.ZERO, ajustes.queda)
	else:
		_torcido = (_torcido + hacia * ajustes.queda).limit_length(ajustes.tope)


## Un muelle que va y viene alrededor de como va a quedar.
func _physics_process(delta: float) -> void:
	_velocidad -= ((_doblez - _torcido) * ajustes.temblor ** 2 + _velocidad * 2.0 * ajustes.calma) * delta
	_doblez += _velocidad * delta
	if _doblez.distance_to(_torcido) < QUIETO and _velocidad.length() < QUIETO * ajustes.temblor:
		_doblez = _torcido
		_velocidad = Vector2.ZERO
		set_physics_process(false)
	_colocar()


func _colocar() -> void:
	var tramos := esqueleto.get_bone_count() - 1
	var giro := Quaternion.IDENTITY
	if not _doblez.is_zero_approx():
		giro = Quaternion(Vector3(_doblez.y, 0.0, -_doblez.x).normalized(), _doblez.length() / tramos)
	for hueso in range(1, tramos + 1):
		# El giro es en los ejes del esqueleto, y cada hueso tiene los suyos.
		var ejes := esqueleto.get_bone_global_rest(hueso).basis.get_rotation_quaternion()
		var en_reposo := esqueleto.get_bone_rest(hueso).basis.get_rotation_quaternion()
		esqueleto.set_bone_pose_rotation(hueso, en_reposo * ejes.inverse() * giro * ejes)
