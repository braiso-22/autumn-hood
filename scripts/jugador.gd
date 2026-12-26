class_name Jugador
extends CharacterBody3D
## Personaje que camina con WASD, corre si lleva un rato caminando, y mira hacia donde va.
## Da patadas sin dejar de andar, con la pierna que va más atrás, y si le dan cae de culo. Quieto y manteniendo la
## tecla de correr, echa una pierna atrás y carga la fuerte. La acción principal usa lo que tenga a mano. Esprinta mientras se mantenga su tecla y quede aguante.

## Echa a esprintar.
signal esprinta
## Guarda algo que aún no llevaba.
signal encontrado(objeto: Objeto)
## Lo han tirado de culo. No avisa si ya estaba en el suelo.
signal derribado
## Ha terminado la animación que le habían puesto. Las que se repiten no terminan.
signal actuacion_acabada

## Por debajo de esta velocidad se considera parado.
const QUIETO := 0.1
## Más despacio que esto, en metros por segundo, resbalando no se gira hacia donde va.
const AL_RESBALAR := 0.5
## Para que lo encuentre quien lo busque sin conocer la escena.
const GRUPO := &"jugador"
const PATADA_DERECHA := &"patada_derecha"
const PATADA_IZQUIERDA := &"patada_izquierda"
## La pierna atrás con la que se carga cada patada.
const CARGAS: Dictionary[StringName, StringName] = {PATADA_DERECHA: &"carga_derecha", PATADA_IZQUIERDA: &"carga_izquierda"}
## Con menos separación que esta, en metros del modelo, ningún pie va detrás del otro.
const PIES_JUNTOS := 0.03
## Por dónde va la animación del derribo, de 0 a 1, cuando está a punto de dar con el culo en el suelo.
const CAYENDO := 0.125

@export var ajustes: AjustesJugador
@export var ajustes_de_maldad: AjustesMaldad

var mochila := Mochila.new()
var memoria := Memoria.new()

var _tiempo_caminando := 0.0
## La pulsación actual de la acción principal es para esprintar, no para usar algo.
var _pulsa_para_esprintar := false
## Hablando, leyendo o llamando a una puerta: no se mueve ni puede usar nada.
var _ocupado := false
## La animación que lleva puesta mientras está ocupado. Vacía si no lleva ninguna en concreto.
var _actuacion := &""
var _parado := true
var _giro := 0.0
## La animación de la última patada, o de la que está cargando. Empieza en la izquierda para que la primera, parado, sea con la derecha.
var _con_la_pierna := PATADA_IZQUIERDA
## La velocidad que traía al empezar la última patada.
var _impetu := Vector3.ZERO
## Por dónde empezó la animación del derribo, de 0 a 1.
var _derribo_desde := 0.0
## Hacia dónde lo frenan en este paso, por el suelo. Cero si no lo frena nada.
var _freno := Vector2.ZERO
## Lo más rápido que puede ir hacia ahí.
var _tope := 0.0

@onready var aguante := Aguante.new(ajustes)
@onready var maldad := Maldad.new(ajustes_de_maldad)
@onready var _derribo := Derribo.new(ajustes)
@onready var _resbalon := Resbalon.new(self, ajustes)

@onready var _alcance: Alcance = $Alcance
@onready var _patada: Patada = $Patada
@onready var _culetazo: AudioStreamPlayer3D = $Culetazo
@onready var _recoger: AudioStreamPlayer = $Recoger
@onready var _modelo: Node3D = $Modelo
@onready var _animacion: AnimationPlayer = $Modelo/AnimationPlayer
@onready var _esqueleto: Skeleton3D = $Modelo/Encapuchado/Skeleton3D


func _ready() -> void:
	_animacion.animation_finished.connect(_al_acabar_una_animacion)


func _physics_process(delta: float) -> void:
	_derribo.avanzar(delta)
	var entrada := Vector2.ZERO if _no_puede_nada() else Input.get_vector(&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	_pulsa_para_esprintar = _pulsa_para_esprintar and Input.is_action_pressed(&"correr") and not _lo_frenan(entrada)
	var ya_esprintaba := aguante.esprintando()
	aguante.avanzar(delta, _pulsa_para_esprintar and not entrada.is_zero_approx(), entrada.is_zero_approx() and _puede_cargar())
	if aguante.esprintando() and not ya_esprintaba:
		esprinta.emit()
	_contar_tiempo_caminando(entrada, delta)
	var plano := _frenar(_velocidad_en_el_suelo(entrada, delta))
	if entrada.is_zero_approx():
		_resbalon.olvidar()
	else:
		plano = _frenar(_resbalon.desviar(plano, delta))
	_freno = Vector2.ZERO
	velocity = Vector3(plano.x, velocity.y, plano.y)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_parado = not _derribo.en_el_suelo() and entrada.is_zero_approx() and Vector2(velocity.x, velocity.z).length() < QUIETO

	_cargar_patada(delta)

	_girar(entrada, delta)
	_animar()


func _unhandled_input(evento: InputEvent) -> void:
	if _no_puede_nada():
		return
	# Con la misma tecla en varias acciones se hacen todas, pero si hay algo que usar, solo eso.
	if Input.is_action_just_pressed_by_event(&"accion_principal", evento) and _usar():
		get_viewport().set_input_as_handled()
		return
	if Input.is_action_just_pressed_by_event(&"correr", evento):
		_pulsa_para_esprintar = true
	if Input.is_action_just_pressed_by_event(&"patada", evento):
		_dar_patada()


## Lo que tenga a mano. Devuelve si había algo.
func _usar() -> bool:
	var objeto := interactuable_a_mano()
	if objeto == null:
		return false
	var hacia := objeto.global_position - global_position
	_giro = atan2(hacia.x, hacia.z)
	objeto.usar()
	return true


func _dar_patada() -> void:
	if _patada.dando():
		return
	if not _patada.cargando():
		_con_la_pierna = _pierna_de_atras()
	_impetu = velocity
	_patada.dar(_rapidez() / ajustes.sprint_velocidad)


## Si ya ha chutado, la patada sale aunque suelte la tecla; si echa a andar, sale como las de andar.
func _cargar_patada(delta: float) -> void:
	if _patada.dando():
		return
	if _puede_cargar() or (_patada.pendiente() and _parado and not _no_puede_nada()):
		if not _patada.cargando():
			_con_la_pierna = _pierna_de_atras()
		_patada.cargar(delta)
		return
	var chutaba := _patada.pendiente()
	_patada.descargar()
	if chutaba and not _no_puede_nada():
		_dar_patada()


## Quieto y con la tecla de correr. Cansado no, como para esprintar.
func _puede_cargar() -> bool:
	return _pulsa_para_esprintar and _parado and not _no_puede_nada() and not _patada.dando() and not aguante.cansado()


## La que va más atrás en este momento. Con los pies juntos, la contraria a la de la última patada.
func _pierna_de_atras() -> StringName:
	var ventaja_derecha := _adelanto(&"pie.D") - _adelanto(&"pie.I")
	if absf(ventaja_derecha) < PIES_JUNTOS:
		return PATADA_IZQUIERDA if _con_la_pierna == PATADA_DERECHA else PATADA_DERECHA
	return PATADA_IZQUIERDA if ventaja_derecha > 0.0 else PATADA_DERECHA


func _adelanto(hueso: StringName) -> float:
	return _esqueleto.get_bone_global_pose(_esqueleto.find_bone(hueso)).origin.z


## Lo que usaría ahora mismo la acción principal. Null si no hay nada o está ocupado.
func interactuable_a_mano() -> Interactuable:
	return null if _no_puede_nada() else _alcance.mas_cercano()


## Ni quiere moverse ni se desliza. Empujando contra algo no está parado, aunque no avance.
func parado() -> bool:
	return _parado


## Lo que ha golpeado ya no está: sigue como venía, aunque se hubiera parado contra ello antes de que llegara el pie.
func atravesar() -> void:
	if _rapidez() < Vector2(_impetu.x, _impetu.z).length():
		velocity = Vector3(_impetu.x, velocity.y, _impetu.z)
		_resbalon.olvidar()


func guardar(objeto: Objeto) -> void:
	var nuevo := not mochila.conoce(objeto)
	mochila.guardar(objeto)
	if nuevo:
		encontrado.emit(objeto)
	else:
		_recoger.play()


func ocupar() -> void:
	_ocupado = true
	_pulsa_para_esprintar = false


## Ocupado con una animación concreta, hasta que lo liberen o le den otra.
func actuar(animacion: StringName) -> void:
	ocupar()
	_actuacion = animacion
	_animar()
	# Sin esperar al siguiente paso, para que no se le vea un instante como estaba.
	_animacion.advance(0.0)


func liberar() -> void:
	_ocupado = false
	_actuacion = &""


## Se gira hacia ahí sin moverse.
func mirar_hacia(punto: Vector3) -> void:
	_giro = atan2(punto.x - global_position.x, punto.z - global_position.z)


## Aparece de golpe en un sitio y mirando hacia un lado, sin que se le vea ir ni girarse.
func colocar(donde: Vector3, giro: float) -> void:
	global_position = donde
	velocity = Vector3.ZERO
	_resbalon.olvidar()
	_giro = giro
	_modelo.rotation.y = giro
	_patada.rotation.y = giro
	reset_physics_interpolation()


## En el próximo paso no irá hacia ahí más rápido que el tope. Para frenarlo de seguido hay que pedirlo en cada paso.
func frenar_hacia(direccion: Vector3, tope: float) -> void:
	_freno = Vector2(direccion.x, direccion.z).normalized()
	_tope = tope


func ocupado() -> bool:
	return _ocupado


## Sale despedido y cae de culo, mirando a quien le ha dado. También si ya estaba en el suelo. No le pasa nada si está a otra cosa.
func derribar(empujon: Vector3) -> void:
	if _ocupado:
		return
	var ya_estaba := _derribo.en_el_suelo()
	# Si ya estaba en el suelo, no se pone de pie para volver a caer.
	_derribo_desde = CAYENDO if ya_estaba else 0.0
	if ya_estaba:
		_animacion.seek(_animacion.get_animation(&"derribo").length * _derribo_desde)
	_derribo.caer()
	_patada.cancelar()
	_pulsa_para_esprintar = false
	velocity = empujon
	_resbalon.olvidar()
	_giro = atan2(-empujon.x, -empujon.z)
	_culetazo.play()
	if not ya_estaba:
		derribado.emit()


func _al_acabar_una_animacion(cual: StringName) -> void:
	if cual == _actuacion:
		actuacion_acabada.emit()


func _no_puede_nada() -> bool:
	return _ocupado or _derribo.en_el_suelo()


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
	var actual := _resbalon.de_partida()
	if _derribo.en_el_suelo():
		return actual.move_toward(Vector2.ZERO, ajustes.derribo_roce * delta)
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


func _frenar(plano: Vector2) -> Vector2:
	return plano - _freno * maxf(plano.dot(_freno) - _tope, 0.0)


## Quiere ir hacia donde lo frenan, y ya no le dejan ni correr: esprintando movería los pies sin avanzar.
func _lo_frenan(entrada: Vector2) -> bool:
	return entrada.dot(_freno) > 0.0 and _tope < ajustes.velocidad * ajustes.aumento_al_correr


func _girar(entrada: Vector2, delta: float) -> void:
	if not entrada.is_zero_approx():
		# Resbalando mira hacia donde va de verdad, para no andar de lado.
		var hacia := entrada
		if _resbalon.resbalando() and _rapidez() > AL_RESBALAR:
			hacia = Vector2(get_real_velocity().x, get_real_velocity().z)
		_giro = atan2(hacia.x, hacia.y)
	_modelo.rotation.y = lerp_angle(_modelo.rotation.y, _giro, 1.0 - exp(-ajustes.giro * delta))
	_patada.rotation.y = _modelo.rotation.y


func _animar() -> void:
	var rapidez := _rapidez()
	if _derribo.en_el_suelo():
		var velocidad := _animacion.get_animation(&"derribo").length * (1.0 - _derribo_desde) / ajustes.derribo_en_el_suelo
		_animacion.play(&"derribo", ajustes.mezcla_de_la_patada, velocidad)
	elif _actuacion:
		_animacion.play(_actuacion, ajustes.mezcla_de_animaciones)
	elif _patada.dando():
		var velocidad := _animacion.get_animation(_con_la_pierna).length / _patada.ajustes.duracion
		var empieza := _animacion.current_animation != _con_la_pierna
		_animacion.play(_con_la_pierna, ajustes.mezcla_de_la_patada, velocidad)
		if empieza:
			# La cargada sigue desde la pierna atrás, sin volver a coger impulso.
			_animacion.seek(_animacion.get_animation(_con_la_pierna).length * _patada.recorrido())
	elif _patada.cargando():
		# La pierna llega atrás a la vez que la carga, y entonces tiembla.
		_animacion.play(CARGAS[_con_la_pierna], _patada.ajustes.tiempo_de_carga, 1.0 if _patada.cargada() else 0.0)
	elif rapidez <= QUIETO:
		_animacion.play(&"quieto", ajustes.mezcla_de_animaciones)
	elif aguante.esprintando():
		# En el modelo, la animación del sprint se llama «dash».
		var ciclos_por_segundo := ajustes.sprint_pasos_por_segundo / 2.0
		_dar_zancadas(&"dash", ajustes.sprint_mezcla, ciclos_por_segundo * _animacion.get_animation(&"dash").length)
	else:
		_dar_zancadas(&"andar", ajustes.mezcla_de_animaciones, rapidez / ajustes.velocidad_de_la_animacion)


## Después de una patada, el pie que ha chutado es el que pisa delante. El ciclo empieza pisando con el derecho y a la mitad, con el izquierdo.
func _dar_zancadas(zancadas: StringName, mezcla: float, velocidad: float) -> void:
	var tras_la_izquierda := _animacion.current_animation == PATADA_IZQUIERDA
	_animacion.play(zancadas, mezcla, velocidad)
	if tras_la_izquierda:
		_animacion.seek(_animacion.get_animation(zancadas).length / 2.0)
