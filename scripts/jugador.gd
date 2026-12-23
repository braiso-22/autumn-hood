class_name Jugador
extends CharacterBody3D
## Personaje que camina con WASD, corre si lleva un rato caminando, esprinta con Espacio mientras
## le quede aguante y mira hacia donde va.

## Por debajo de esta velocidad se considera parado.
const QUIETO := 0.1

@export var ajustes: AjustesJugador

var _tiempo_caminando := 0.0

@onready var aguante := Aguante.new(ajustes)

@onready var _modelo: Node3D = $Modelo
@onready var _animacion: AnimationPlayer = $Modelo/AnimationPlayer


func _physics_process(delta: float) -> void:
	var entrada := Input.get_vector(&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	aguante.avanzar(delta, Input.is_action_pressed(&"esprintar") and not entrada.is_zero_approx())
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
	if aguante.cansado():
		_tiempo_caminando = minf(_tiempo_caminando, ajustes.tiempo_hasta_correr)


func _velocidad_en_el_suelo(entrada: Vector2, delta: float) -> Vector2:
	var actual := Vector2(velocity.x, velocity.z)
	if aguante.esprintando():
		# Gira sin perder velocidad, para que a tanta rapidez no derrape.
		return entrada.normalized() * move_toward(actual.length(), ajustes.sprint_velocidad, ajustes.sprint_aceleracion * delta)
	# Al acabar el sprint se vuelve de golpe a la velocidad normal, sin patinar.
	actual = actual.limit_length(ajustes.velocidad * ajustes.aumento_al_correr)
	var transicion := maxf(ajustes.transicion_a_correr, 0.001)
	var carrera := smoothstep(0.0, 1.0, (_tiempo_caminando - ajustes.tiempo_hasta_correr) / transicion)
	var maxima := ajustes.velocidad * lerpf(1.0, ajustes.aumento_al_correr, carrera)
	if entrada.is_zero_approx():
		return actual.move_toward(Vector2.ZERO, ajustes.agarre * delta)
	# Lo que ya lleva hacia donde se pulsa se conserva; lo que va de lado se corta enseguida para no derrapar.
	var rumbo := entrada.normalized()
	var de_frente := actual.dot(rumbo)
	var de_lado := actual - rumbo * de_frente
	var empuje := ajustes.agarre if de_frente < 0.0 else ajustes.aceleracion
	return rumbo * move_toward(de_frente, entrada.length() * maxima, empuje * delta) + de_lado.move_toward(Vector2.ZERO, ajustes.agarre * delta)


func _girar(entrada: Vector2, delta: float) -> void:
	if not entrada.is_zero_approx():
		_modelo.rotation.y = lerp_angle(_modelo.rotation.y, atan2(entrada.x, entrada.y), 1.0 - exp(-ajustes.giro * delta))


func _animar() -> void:
	var rapidez := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	if rapidez <= QUIETO:
		_animacion.play(&"quieto", ajustes.mezcla_de_animaciones)
	elif aguante.esprintando():
		# En el modelo, la animación del sprint se llama «dash».
		var ciclos_por_segundo := ajustes.sprint_pasos_por_segundo / 2.0
		_animacion.play(&"dash", ajustes.sprint_mezcla, ciclos_por_segundo * _animacion.get_animation(&"dash").length)
	else:
		_animacion.play(&"andar", ajustes.mezcla_de_animaciones, rapidez / ajustes.velocidad_de_la_animacion)
