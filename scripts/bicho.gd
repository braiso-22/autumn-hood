class_name Bicho
extends CharacterBody3D
## Bicho que cuida su zona: pasea, y si el personaje entra y se acerca, avisa y embiste en línea recta.
## Lo que hace en cada momento lo decide su instinto; aquí se mueve, se choca y se anima.
## Al morir se deshace en hojas en el sitio.
## El modelo mira hacia +Z y trae las animaciones quieto, andar, aviso, retroceso, embestida, volcarse, volcado, levantarse y lanzado.

## Acaba de morir. Ya no se le ve, no choca ni se le puede golpear, aunque las hojas tarden un poco en caer.
signal muerto

const INTENTOS_DE_PASEO := 8
## Lo de frente que hay que dar contra algo para estamparse: 0 es rozarlo y 1, de lleno.
const DE_LLENO := 0.5
## Lo cerca que basta con llegar.
const LLEGADA := 0.15
## Lo que se separan entre sí las gotas que suelta a la vez, y lo que se desvía cada una, en radianes.
const GOTAS_SEPARACION := 1.2
const GOTAS_DESVIO := 0.35

@export var ajustes: AjustesBicho
## No ataca fuera de su zona ni se sale al embestir. El centro es el sitio en el que empieza.
@export_range(1.0, 50.0, 0.5, "suffix:m") var radio_de_la_zona := 6.0
@export var modelo: Node3D
@export var animacion: AnimationPlayer
@export var golpeable: Golpeable
@export var golpe: AudioStreamPlayer3D
## Suena en bucle mientras se sacude para avisar.
@export var sonajero: AudioStreamPlayer3D
## La última sacudida, más fuerte, justo antes de embestir.
@export var sonajero_golpe: AudioStreamPlayer3D
@export var hojas: EstallidoDeHojas
@export var cara: Cara
## Lo que suelta al pelear: algo que se coge, con un Escondido y un Recogible. Vacío si no suelta nada.
@export var gota: PackedScene

var _giro := 0.0
var _rumbo := Vector3.ZERO
var _recorrido := 0.0
var _pausa := 0.0

@onready var _instinto := Instinto.new(ajustes)
@onready var _jugador: Jugador = get_tree().get_first_node_in_group(Jugador.GRUPO)
@onready var _centro := global_position
@onready var _destino := global_position


func _ready() -> void:
	_instinto.cambiado.connect(_al_cambiar)
	_instinto.suelta.connect(_soltar)
	_giro = randf() * TAU
	modelo.rotation.y = _giro
	cara.gesto = _gesto()


func _physics_process(delta: float) -> void:
	_instinto.avanzar(delta, _ve_al_jugador())
	match _instinto.estado():
		Instinto.Estado.PASEANDO:
			_pasear(delta)
		Instinto.Estado.AVISANDO:
			_mirar_hacia(_jugador.global_position)
			if _instinto.cogiendo_impulso():
				_coger_impulso()
			else:
				_ir(Vector3.ZERO)
		Instinto.Estado.EMBISTIENDO:
			_embestir(delta)
		Instinto.Estado.LANZADO, Instinto.Estado.VOLCADO:
			if is_on_floor():
				_ir(_en_el_suelo(velocity).move_toward(Vector3.ZERO, ajustes.roce * delta))
	if not is_on_floor():
		velocity += get_gravity() * delta
	var antes := _en_el_suelo(velocity)
	move_and_slide()
	if _instinto.estado() == Instinto.Estado.EMBISTIENDO:
		_recorrido += _en_el_suelo(get_position_delta()).length()
		_mirar_si_choca(antes)
	modelo.rotation.y = lerp_angle(modelo.rotation.y, _giro, 1.0 - exp(-ajustes.giro * delta))
	_animar_paseo()
	cara.gesto = _gesto()


## Sale andando desde un agujero hasta el sitio en el que empieza. Hasta que llega no ve, no choca ni se le puede golpear.
func salir_de(agujero: Vector3) -> void:
	var capa := collision_layer
	collision_layer = 0
	golpeable.monitorable = false
	set_physics_process(false)
	global_position = agujero
	_mirar_hacia(_centro)
	modelo.rotation.y = _giro
	animacion.play(&"andar", -1.0, ajustes.salida_velocidad / ajustes.velocidad_de_la_animacion)
	var paseo := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	paseo.tween_property(self, ^"global_position", _centro, agujero.distance_to(_centro) / ajustes.salida_velocidad)
	await paseo.finished
	collision_layer = capa
	golpeable.monitorable = true
	set_physics_process(true)


func recibir(impulso: Vector3, fuerte: bool) -> void:
	var embestia := _instinto.estado() == Instinto.Estado.EMBISTIENDO
	velocity = (impulso / ajustes.peso * (ajustes.de_frente if embestia else 1.0)).limit_length(ajustes.lanzado_tope)
	# De los fuertes se oye el castañazo.
	if not fuerte:
		golpe.play()
	_instinto.recibir_patada(fuerte)


func _al_cambiar(estado: Instinto.Estado) -> void:
	if estado != Instinto.Estado.AVISANDO:
		sonajero.stop()
	match estado:
		Instinto.Estado.PASEANDO:
			_pausa = 0.0
			_destino = global_position
			if animacion.current_animation in [&"volcado", &"volcarse"]:
				animacion.play(&"levantarse", ajustes.mezcla_de_animaciones)
		Instinto.Estado.AVISANDO:
			animacion.play(&"aviso", ajustes.mezcla_de_animaciones)
			sonajero.play()
		Instinto.Estado.EMBISTIENDO:
			_rumbo = _en_el_suelo(global_position.direction_to(_jugador.global_position)).normalized()
			_recorrido = 0.0
			_mirar_hacia(_jugador.global_position)
			animacion.play(&"embestida", ajustes.mezcla_de_animaciones)
		Instinto.Estado.LANZADO:
			animacion.play(&"lanzado", ajustes.mezcla_de_animaciones)
		Instinto.Estado.VOLCADO:
			animacion.play(&"volcarse")
			animacion.queue(&"volcado")
		Instinto.Estado.MUERTO:
			_deshacerse()


## Con la última patada se deshace donde está, y quien la da pasa a través.
func _deshacerse() -> void:
	# Se avisa desde un choque, así que lo físico se cambia al acabar este paso.
	golpeable.set_deferred(&"monitorable", false)
	set_deferred(&"collision_layer", 0)
	set_physics_process(false)
	# Con ella se callan también sus pasos.
	animacion.stop()
	modelo.hide()
	_jugador.atravesar()
	muerto.emit()
	hojas.soltar(velocity)
	await hojas.acabado
	queue_free()


## Salen hacia donde va él: por delante de quien le ha dado, o lejos de aquello contra lo que se ha estampado.
func _soltar(gotas: int) -> void:
	if gota == null:
		return
	var rumbo := _en_el_suelo(velocity)
	for i in gotas:
		var giro := (i - (gotas - 1) / 2.0) * GOTAS_SEPARACION + randf_range(-GOTAS_DESVIO, GOTAS_DESVIO)
		# Se avisa desde un choque, así que lo físico se añade al acabar este paso.
		Escondido.soltar.call_deferred(gota, hojas, get_parent(), _jugador, rumbo.rotated(Vector3.UP, giro))


## Quien ha marcado en las porterías, mientras no le pegue.
func _es_amigo() -> bool:
	return _jugador.amigo_de_los_castanitos() and not _instinto.enfadado()


## Rojo desde que coge impulso hasta que acaba de embestir.
func _gesto() -> Cara.Gesto:
	if _instinto.cogiendo_impulso() or _instinto.estado() == Instinto.Estado.EMBISTIENDO:
		return Cara.Gesto.FURIOSO
	return Cara.Gesto.CONTENTO if _es_amigo() else Cara.Gesto.ENFADADO


## Solo le importa quien entra en su zona, y a los amigos los deja en paz mientras no le peguen. Una vez que avisa, hay que alejarse algo más para que lo deje.
func _ve_al_jugador() -> bool:
	if _es_amigo():
		return false
	var hasta := ajustes.ve_hasta
	if _instinto.estado() == Instinto.Estado.AVISANDO:
		hasta += ajustes.margen_para_dejarlo
	var donde := _jugador.global_position
	return _en_el_suelo(donde - global_position).length() <= hasta and _en_el_suelo(donde - _centro).length() <= radio_de_la_zona


func _pasear(delta: float) -> void:
	_pausa = maxf(_pausa - delta, 0.0)
	if _instinto.descansando() or _pausa > 0.0:
		_ir(Vector3.ZERO)
		return
	var hacia := _en_el_suelo(_destino - global_position)
	# Rozar algo de lado no es toparse con ello: si no, no sabría salir de un rincón.
	var topa := is_on_wall() and get_wall_normal().dot(hacia.normalized()) < -0.5
	if hacia.length() < LLEGADA or topa:
		_pausa = randf_range(ajustes.paseo_pausa.x, ajustes.paseo_pausa.y)
		_destino = _otro_destino()
		return
	_mirar_hacia(_destino)
	# Anda hacia donde mira, y más despacio mientras se gira, para no ir de lado.
	var frente := modelo.global_basis.z.normalized()
	_ir(frente * ajustes.paseo_velocidad * maxf(frente.dot(hacia.normalized()), 0.0))


## Un sitio de su zona al que se pueda ir en línea recta. Si no encuentra ninguno, prueba con el último.
func _otro_destino() -> Vector3:
	var sitio := _centro
	for i in INTENTOS_DE_PASEO:
		sitio = _centro + Vector3.BACK.rotated(Vector3.UP, randf() * TAU) * ajustes.paseo_radio * sqrt(randf())
		# Un poco levantado, para que no cuente el suelo que pisa.
		if not test_move(global_transform.translated(Vector3.UP * 0.05), _en_el_suelo(sitio - global_position)):
			break
	return sitio


## La última sacudida: un golpe de sonajero y un pasito atrás, cada vez más despacio hasta que arranca.
func _coger_impulso() -> void:
	if animacion.assigned_animation != &"retroceso":
		sonajero.stop()
		sonajero_golpe.play()
		animacion.play(&"retroceso", ajustes.mezcla_del_retroceso, animacion.get_animation(&"retroceso").length / ajustes.ultima_sacudida)
	var atras := -_en_el_suelo(modelo.global_basis.z).normalized()
	_ir(atras * 2.0 * ajustes.retroceso / ajustes.ultima_sacudida * _instinto.le_queda() / ajustes.ultima_sacudida)


## Corre hacia donde estaba el personaje, y frena a tiempo para no salirse de su zona.
func _embestir(delta: float) -> void:
	var queda := minf(ajustes.embestida_largo - _recorrido, _hasta_el_borde_de_la_zona())
	if queda <= LLEGADA:
		_instinto.parar()
		return
	var rapidez := move_toward(_en_el_suelo(velocity).length(), ajustes.embestida_velocidad, ajustes.embestida_aceleracion * delta)
	_ir(_rumbo * minf(rapidez, sqrt(2.0 * ajustes.embestida_freno * queda)))


func _hasta_el_borde_de_la_zona() -> float:
	var al_centro := _en_el_suelo(_centro - global_position)
	var a_lo_largo := al_centro.dot(_rumbo)
	var dentro := radio_de_la_zona ** 2 - (al_centro.length_squared() - a_lo_largo ** 2)
	return 0.0 if dentro <= 0.0 else a_lo_largo + sqrt(dentro)


func _mirar_si_choca(velocidad: Vector3) -> void:
	for i in get_slide_collision_count():
		var choque := get_slide_collision(i)
		if choque.get_collider() is Jugador:
			_ir(Vector3.ZERO)
			_jugador.derribar(_rumbo * ajustes.empujon.x + Vector3.UP * ajustes.empujon.y)
			_instinto.parar()
			return
		if choque.get_normal().dot(_rumbo) > -DE_LLENO:
			continue
		if velocidad.length() < ajustes.embestida_minimo_para_volcar:
			_instinto.parar()
			return
		velocity = -_rumbo * ajustes.rebote.x + Vector3.UP * ajustes.rebote.y
		golpe.play()
		_instinto.chocar()
		return


func _mirar_hacia(punto: Vector3) -> void:
	var hacia := punto - global_position
	_giro = atan2(hacia.x, hacia.z)


## Cambia la velocidad por el suelo sin tocar la de caída.
func _ir(por_el_suelo: Vector3) -> void:
	velocity = Vector3(por_el_suelo.x, velocity.y, por_el_suelo.z)


func _en_el_suelo(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


## Las demás animaciones se ponen al cambiar de estado.
func _animar_paseo() -> void:
	if _instinto.estado() != Instinto.Estado.PASEANDO or animacion.current_animation == &"levantarse":
		return
	var rapidez := _en_el_suelo(velocity).length()
	if rapidez < Jugador.QUIETO:
		animacion.play(&"quieto", ajustes.mezcla_de_animaciones)
	else:
		animacion.play(&"andar", ajustes.mezcla_de_animaciones, rapidez / ajustes.velocidad_de_la_animacion)
