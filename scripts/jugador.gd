class_name Jugador
extends CharacterBody3D
## Personaje que camina con WASD, corre si lleva un rato caminando, y mira hacia donde va.
## Da patadas sin dejar de andar. La acción principal usa lo que tenga a mano; si no hay nada, esprinta mientras se mantenga pulsada y quede aguante.

## Por debajo de esta velocidad se considera parado.
const QUIETO := 0.1

@export var ajustes: AjustesJugador

var mochila := Mochila.new()

var _tiempo_caminando := 0.0
## La pulsación actual de la acción principal es para esprintar, no para usar algo.
var _pulsa_para_esprintar := false
## Hablando, leyendo o llamando a una puerta: no se mueve ni puede usar nada.
var _ocupado := false
var _parado := true
var _giro := 0.0

@onready var aguante := Aguante.new(ajustes)

@onready var _alcance: Alcance = $Alcance
@onready var _patada: Patada = $Patada
@onready var _modelo: Node3D = $Modelo
@onready var _animacion: AnimationPlayer = $Modelo/AnimationPlayer


func _physics_process(delta: float) -> void:
	var entrada := Vector2.ZERO if _ocupado else Input.get_vector(&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	_pulsa_para_esprintar = _pulsa_para_esprintar and Input.is_action_pressed(&"accion_principal")
	aguante.avanzar(delta, _pulsa_para_esprintar and not entrada.is_zero_approx())
	_contar_tiempo_caminando(entrada, delta)
	var plano := _velocidad_en_el_suelo(entrada, delta)
	velocity = Vector3(plano.x, velocity.y, plano.y)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_parado = entrada.is_zero_approx() and Vector2(velocity.x, velocity.z).length() < QUIETO

	_girar(entrada, delta)
	_animar()


func _unhandled_input(evento: InputEvent) -> void:
	if _ocupado:
		return
	if evento.is_action_pressed(&"accion_principal"):
		get_viewport().set_input_as_handled()
		_usar_o_esprintar()
	elif evento.is_action_pressed(&"patada"):
		get_viewport().set_input_as_handled()
		_patada.dar(_rapidez() / ajustes.sprint_velocidad)


func _usar_o_esprintar() -> void:
	var objeto := interactuable_a_mano()
	if objeto:
		var hacia := objeto.global_position - global_position
		_giro = atan2(hacia.x, hacia.z)
		objeto.usar()
	else:
		_pulsa_para_esprintar = true


## Lo que usaría ahora mismo la acción principal. Null si no hay nada o está ocupado.
func interactuable_a_mano() -> Interactuable:
	return null if _ocupado else _alcance.mas_cercano()


## Ni quiere moverse ni se desliza. Empujando contra algo no está parado, aunque no avance.
func parado() -> bool:
	return _parado


func guardar(objeto: Objeto) -> void:
	mochila.guardar(objeto)


func ocupar() -> void:
	_ocupado = true
	_pulsa_para_esprintar = false


func liberar() -> void:
	_ocupado = false


## Lo que avanza de verdad por el suelo, también si algo lo frena.
func _rapidez() -> float:
	return Vector2(get_real_velocity().x, get_real_velocity().z).length()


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
		_giro = atan2(entrada.x, entrada.y)
	_modelo.rotation.y = lerp_angle(_modelo.rotation.y, _giro, 1.0 - exp(-ajustes.giro * delta))
	_patada.rotation.y = _modelo.rotation.y


func _animar() -> void:
	var rapidez := _rapidez()
	if _patada.dando():
		var velocidad := _animacion.get_animation(&"patada").length / _patada.ajustes.duracion
		_animacion.play(&"patada", ajustes.mezcla_de_la_patada, velocidad)
	elif rapidez <= QUIETO:
		_animacion.play(&"quieto", ajustes.mezcla_de_animaciones)
	elif aguante.esprintando():
		# En el modelo, la animación del sprint se llama «dash».
		var ciclos_por_segundo := ajustes.sprint_pasos_por_segundo / 2.0
		_animacion.play(&"dash", ajustes.sprint_mezcla, ciclos_por_segundo * _animacion.get_animation(&"dash").length)
	else:
		_animacion.play(&"andar", ajustes.mezcla_de_animaciones, rapidez / ajustes.velocidad_de_la_animacion)
