class_name Jugador
extends CharacterBody3D
## Personaje que camina con WASD, corre si lleva un rato caminando, hace un dash con Espacio y mira hacia donde va.

## Por debajo de esta velocidad se considera parado.
const QUIETO := 0.1

@export var ajustes: AjustesJugador

var _dash := Dash.new()
var _tiempo_caminando := 0.0

@onready var _modelo: Node3D = $Modelo
@onready var _animacion: AnimationPlayer = $Modelo/AnimationPlayer


func _physics_process(delta: float) -> void:
	var entrada := Input.get_vector(&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	_dash.avanzar(delta)
	if Input.is_action_just_pressed(&"dash"):
		_dash.empezar(entrada if not entrada.is_zero_approx() else _mirada(), ajustes.dash_duracion, ajustes.dash_recarga)

	_contar_tiempo_caminando(entrada, delta)
	var plano := _velocidad_en_el_suelo(entrada, delta)
	velocity = Vector3(plano.x, velocity.y, plano.y)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	_girar(entrada, delta)
	_animar()


## Solo vuelve a cero al detenerse, así cambiar de tecla sin parar no corta la carrera.
func _contar_tiempo_caminando(entrada: Vector2, delta: float) -> void:
	if not entrada.is_zero_approx():
		_tiempo_caminando += delta
	elif Vector2(velocity.x, velocity.z).length() < QUIETO:
		_tiempo_caminando = 0.0


func _velocidad_en_el_suelo(entrada: Vector2, delta: float) -> Vector2:
	if _dash.en_marcha():
		return _dash.direccion * ajustes.dash_distancia / ajustes.dash_duracion
	var transicion := maxf(ajustes.transicion_a_correr, 0.001)
	var carrera := smoothstep(0.0, 1.0, (_tiempo_caminando - ajustes.tiempo_hasta_correr) / transicion)
	var maxima := ajustes.velocidad * lerpf(1.0, ajustes.aumento_al_correr, carrera)
	# Al acabar el dash se vuelve de golpe a la velocidad normal, sin patinar.
	var actual := Vector2(velocity.x, velocity.z).limit_length(ajustes.velocidad * ajustes.aumento_al_correr)
	if entrada.is_zero_approx():
		return actual.move_toward(Vector2.ZERO, ajustes.agarre * delta)
	# Lo que ya lleva hacia donde se pulsa se conserva; lo que va de lado se corta enseguida para no derrapar.
	var rumbo := entrada.normalized()
	var de_frente := actual.dot(rumbo)
	var de_lado := actual - rumbo * de_frente
	var empuje := ajustes.agarre if de_frente < 0.0 else ajustes.aceleracion
	return rumbo * move_toward(de_frente, entrada.length() * maxima, empuje * delta) + de_lado.move_toward(Vector2.ZERO, ajustes.agarre * delta)


func _girar(entrada: Vector2, delta: float) -> void:
	if _dash.en_marcha():
		_modelo.rotation.y = atan2(_dash.direccion.x, _dash.direccion.y)
	elif not entrada.is_zero_approx():
		_modelo.rotation.y = lerp_angle(_modelo.rotation.y, atan2(entrada.x, entrada.y), 1.0 - exp(-ajustes.giro * delta))


func _mirada() -> Vector2:
	return Vector2(sin(_modelo.rotation.y), cos(_modelo.rotation.y))


func _animar() -> void:
	var rapidez := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	if _dash.en_marcha():
		var ciclos_por_segundo := ajustes.dash_pasos_por_segundo / 2.0
		_animacion.play(&"dash", ajustes.mezcla_del_dash, ciclos_por_segundo * _animacion.get_animation(&"dash").length)
	elif rapidez > QUIETO:
		_animacion.play(&"andar", ajustes.mezcla_de_animaciones, rapidez / ajustes.velocidad_de_la_animacion)
	else:
		_animacion.play(&"quieto", ajustes.mezcla_de_animaciones)
