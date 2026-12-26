class_name Volador
extends Node3D
## Castañito que sale de un matorral y se va volando por un camino. No ve, no choca ni se le puede golpear: solo sabe irse, y al llegar desaparece.
## El modelo mira hacia +Z y trae la animación volar.

## Ya ha mirado a quien tenía que mirar y sigue su camino.
signal ya_ha_mirado

## Lo que dura la burla sin el eco. Va con fuentes/sonidos/pedorreta.py.
const SOPLIDO := 0.95

@export var modelo: Node3D
@export var hojas: EstallidoDeHojas
@export var matorral: AudioStreamPlayer3D
@export var alas: AudioStreamPlayer3D
## Lo que le suelta a quien mira, ya de cara a él.
@export var burla: AudioStreamPlayer3D
## Lo que salpica mientras sopla.
@export var gotitas: CPUParticles3D
## Lo que se agita el matorral antes de que salga.
@export_range(0.0, 3.0, 0.05, "suffix:s") var agitado := 0.45
@export_range(0.5, 20.0, 0.1, "suffix:m/s") var rapidez := 5.0
@export_range(0.5, 40.0, 0.1, "suffix:m/s²") var aceleracion := 4.0
@export_range(1.0, 30.0, 0.5) var giro := 7.0
## Lo que se bambolea a los lados y arriba y abajo, porque es gordito y le cuesta.
@export var vaiven := Vector2(0.2, 0.14)
## Cuánto cambia la rapidez y el tono de las alas de uno a otro.
@export_range(0.0, 0.5, 0.01) var variacion := 0.12
## Si se para a mirar, lo que mira.
@export_range(0.0, 10.0, 0.1, "suffix:s") var mirada := 2.1
## Lo que tarda en girarse antes de la burla.
@export_range(0.0, 5.0, 0.05, "suffix:s") var al_girarse := 0.5

var _camino: Curve3D
## Los metros de camino a los que se para, y a quién mira. Null si no se para.
var _parada := 0.0
var _mira_a: Node3D
var _avance := 0.0
var _ahora := 0.0
var _tiempo := randf() * 100.0


func _ready() -> void:
	set_physics_process(false)
	modelo.hide()


## El camino, en metros del mundo, empieza dentro del matorral.
func irse(camino: Curve3D, parada := 0.0, mira_a: Node3D = null) -> void:
	_camino = camino
	_parada = parada
	_mira_a = mira_a
	var suerte := randf_range(1.0 - variacion, 1.0 + variacion)
	rapidez *= suerte
	alas.pitch_scale *= suerte
	global_position = camino.sample_baked(0.0)
	rotation.y = _rumbo(camino.sample_baked(2.0) - global_position)
	reset_physics_interpolation()
	matorral.play()
	var salida := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	salida.tween_interval(agitado)
	salida.tween_callback(_despegar)


func _despegar() -> void:
	modelo.show()
	hojas.soltar(Vector3.UP)
	alas.play()
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	_tiempo += delta
	var tope := rapidez
	var hacia := _camino.sample_baked(_avance + 0.5) - _camino.sample_baked(_avance)
	if _mira_a:
		var falta := maxf(_parada - _avance, 0.0)
		# Lo justo para llegar parado.
		tope = minf(rapidez, sqrt(2.0 * aceleracion * falta))
		if falta < 0.1:
			hacia = _mira_a.global_position - global_position
			if mirada > 0.0 and al_girarse > 0.0:
				al_girarse -= delta
				if al_girarse <= 0.0:
					burla.play()
			mirada -= delta
			if mirada <= 0.0:
				_mira_a = null
				ya_ha_mirado.emit()
	_ahora = minf(move_toward(_ahora, tope, aceleracion * delta), maxf(tope, 0.05))
	_avance += _ahora * delta
	if _avance >= _camino.get_baked_length():
		queue_free()
		return
	var suelto := minf(_avance, 1.0)
	global_position = _camino.sample_baked(_avance, true) + Vector3(sin(_tiempo * 2.3) * vaiven.x, sin(_tiempo * 3.7) * vaiven.y, 0.0) * suelto
	var antes := rotation.y
	rotation.y = lerp_angle(antes, _rumbo(hacia), 1.0 - exp(-giro * delta))
	# Se inclina hacia donde gira.
	var inclinado := clampf(-angle_difference(antes, rotation.y) / delta * 0.18, -0.5, 0.5) + sin(_tiempo * 2.9) * 0.08
	# Se sacude entero mientras la suelta.
	var sopla := burla.playing and burla.get_playback_position() < SOPLIDO
	gotitas.emitting = sopla
	modelo.position.x = sin(_tiempo * 95.0) * 0.012 if sopla else 0.0
	modelo.rotation.z = lerpf(modelo.rotation.z, inclinado, 1.0 - exp(-giro * delta))


func _rumbo(hacia: Vector3) -> float:
	return atan2(hacia.x, hacia.z) if Vector2(hacia.x, hacia.z).length() > 0.05 else rotation.y
