class_name Gigante
extends CharacterBody3D
## El castañito gigante. Golpea el suelo y caen bellotas, salta de un sitio a otro y, según sus ajustes, también embiste.
## Lo que toca en cada momento lo decide su furia; aquí se mueve, se choca y se anima. No sabe por qué lucha ni qué pasa al acabar.

## Algo ha hecho temblar el suelo. La fuerza va de 0 a 1. Los segundos, lo que retumba; cero si es un golpe seco.
signal temblor(fuerza: float, segundos: float)
## Se ha ido de un salto.
signal huido
signal muerto
## El personaje no aguanta más.
signal vence
## Los bellotazos que le quedan, de cuántos y cuántos van en cada ronda.
signal vidas_cambiadas(quedan: int, total: int, por_ronda: int)
## Las caídas que le quedan al personaje y las que aguanta: cero si en esta pelea no se pierde.
signal vidas_del_personaje_cambiadas(quedan: int, total: int)

const INTENTOS := 24
## Lo que tiene que haber libre alrededor de una bellota.
const HUECO := 0.45
## Lo que se separan entre sí las que caen a la vez.
const SEPARACION := 1.3
## Hacia los lados del personaje, lo que se pueden abrir, en radianes.
const ABANICO := 1.4
## Lo de frente que hay que dar contra algo para que lo pare: 0 es rozarlo y 1, de lleno.
const DE_LLENO := 0.5
const LLEGADA := 0.2
## Lo que se levanta y se inclina hacia atrás antes de golpear el suelo.
const ALZADO := 0.9
const INCLINADO := 0.35
const ALTURA_DE_CAIDA := 16.0
## Los saltitos que da al reírse, uno por carcajada, y lo que sube en cada uno.
const CARCAJADAS := 4
const SALTITO := 0.3

@export var bellota: PackedScene
@export var bomba: PackedScene
## Lo que suelta con cada bellotazo: algo que se coge, con un Escondido y un Recogible.
@export var gota: PackedScene
## Lo que deja en el suelo al perder, también para cogerlo.
@export var trofeo: PackedScene
## La resina, tal como va en la mochila. Es lo que se le cae al personaje cuando le embiste.
@export var resina: Objeto
## Lo que gira, se levanta y se aplasta. Dentro va el modelo, que mira hacia +Z.
@export var cuerpo: Node3D
@export var animacion: AnimationPlayer
@export var choque: CollisionShape3D
## El que se le rompe al perder.
@export var colmillo: Node3D
@export var cara: Cara
## De donde sale la resina. Se coloca donde le hayan dado.
@export var herida: Node3D
@export var pisoton: AudioStreamPlayer3D
## El de sus saltos con los ojos rojos.
@export var estruendo: AudioStreamPlayer3D
@export var quejido: AudioStreamPlayer3D
@export var risa: AudioStreamPlayer3D
@export var sonajero: AudioStreamPlayer3D
@export var hojas: EstallidoDeHojas

## Se ponen antes de que entre en la escena.
var ajustes: AjustesGigante
## De aquí no se sale al embestir, ni caen bellotas fuera. En metros de la escena, x y z.
var zona: Rect2
## Los sitios a los que salta.
var sitios: Array[Vector3] = []
## Por donde se va al huir.
var escape := Vector3.ZERO

var _giro := 0.0
var _rumbo := Vector3.ZERO
var _recorrido := 0.0
var _sitio := Vector3.ZERO
var _aplaste: Tween

@onready var _furia := Furia.new(ajustes)
@onready var _jugador: Jugador = get_tree().get_first_node_in_group(Jugador.GRUPO)


func _ready() -> void:
	_furia.cambiado.connect(_al_cambiar)
	_furia.golpea.connect(_golpear_el_suelo)
	_furia.vence.connect(vence.emit)
	_jugador.derribado.connect(_al_tirarlo)
	cara.gesto = ajustes.gesto
	animacion.play(&"quieto")


func _physics_process(delta: float) -> void:
	_furia.avanzar(delta)
	match _furia.estado():
		Furia.Estado.GOLPEANDO:
			_mirar_hacia(_jugador.global_position)
			_amenazar()
		Furia.Estado.EMBISTIENDO:
			_embestir(delta)
	cuerpo.rotation.y = lerp_angle(cuerpo.rotation.y, _giro, 1.0 - exp(-ajustes.giro * _furia.prisa() * delta))


## Cae del cielo, y ahí empieza la pelea.
func caer_en(sitio: Vector3) -> void:
	_sitio = sitio
	choque.disabled = true
	global_position = sitio + Vector3.UP * ALTURA_DE_CAIDA
	_mirar_hacia(_jugador.global_position)
	cuerpo.rotation.y = _giro
	reset_physics_interpolation()
	var caida := _tween_fisico()
	caida.tween_property(self, ^"global_position", sitio, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	caida.tween_callback(_aterrizar)


func recibir(proyectil: Proyectil) -> void:
	var desde := _en_el_suelo(proyectil.global_position - global_position).normalized()
	if proyectil.explota:
		_furia.recibir_bombazo()
		return
	if not _furia.recibir_bellotazo():
		return
	_avisar_de_las_vidas()
	_aplastarse(0.25)
	quejido.play()
	temblor.emit(0.5, 0.0)
	herida.global_position = global_position + desde * 1.4 + Vector3.UP
	# Se avisa desde un choque, así que lo físico se añade al acabar este paso.
	Escondido.soltar.call_deferred(gota, herida, get_parent(), _jugador, desde.rotated(Vector3.UP, randf_range(-0.6, 0.6)))


func _al_cambiar(estado: Furia.Estado) -> void:
	sonajero.stop()
	_alzar(0.0)
	animacion.speed_scale = _furia.prisa()
	match estado:
		Furia.Estado.GOLPEANDO:
			animacion.play(&"quieto", 0.15)
		Furia.Estado.EMBISTIENDO:
			velocity = Vector3.ZERO
			_recorrido = 0.0
			_rumbo = _en_el_suelo(_jugador.global_position - global_position).normalized()
			animacion.play(&"embestida", 0.1, 0.6)
		Furia.Estado.RIENDO:
			animacion.play(&"quieto", 0.1, 3.0)
			_reirse()
		Furia.Estado.SALTANDO:
			_sitio = _otro_sitio()
			_saltar(_sitio, ajustes.salto_altura, ajustes.salto_duracion, _aterrizar)
			if _enfadado() and cara.gesto != Cara.Gesto.FURIOSO:
				_enrojecer()
		Furia.Estado.HUYENDO:
			_romper_colmillo()
			_saltar(escape, ajustes.salto_altura * 1.6, ajustes.salto_duracion * 1.7, _irse)
		Furia.Estado.PANZA_ARRIBA:
			animacion.play(&"volcarse")
			animacion.queue(&"volcado")
			_esperar_y(1.6, _tirar_bomba)
		Furia.Estado.MUERTO:
			_romper_colmillo()
			_deshacerse.call_deferred()


## Se le ve venir: se levanta para golpear el suelo, o tiembla para embestir.
func _amenazar() -> void:
	var cuanto := _furia.amenaza()
	if _furia.va_a_embestir():
		if cuanto > 0.0 and not sonajero.playing:
			sonajero.play()
			animacion.play(&"aviso", 0.1)
		return
	# Sube despacio y, al final, baja de golpe.
	_alzar(ease(cuanto / 0.85, 0.5) if cuanto < 0.85 else 1.0 - ((cuanto - 0.85) / 0.15) ** 2)


func _alzar(cuanto: float) -> void:
	cuerpo.position.y = ALZADO * cuanto
	cuerpo.rotation.x = -INCLINADO * cuanto


func _golpear_el_suelo() -> void:
	_alzar(0.0)
	_retumbar(1.0, false)
	_pisar()
	var caidas: Array[Vector3] = []
	for i in ajustes.bellotas:
		# La primera va a por el personaje.
		var sitio := _sitio_para_caer(caidas, i == 0)
		if sitio.is_finite():
			caidas.append(sitio)
			_tirar(bellota, sitio)


## Con los ojos rojos.
func _enfadado() -> bool:
	return ajustes.ojos_rojos_al_final and _furia.ultima_ronda()


## El ruido y el temblor de un golpe suyo contra el suelo. Los de los saltos, enfadado, duran más.
func _retumbar(fuerza: float, de_un_salto: bool) -> void:
	var mucho := de_un_salto and _enfadado()
	(estruendo if mucho else pisoton).play()
	temblor.emit(fuerza, ajustes.salto_retumba if mucho else 0.0)


## Se aplasta contra el suelo, y tira a quien esté cerca.
func _pisar() -> void:
	_aplastarse(0.18)
	var hacia := _en_el_suelo(_jugador.global_position - global_position)
	if hacia.length() <= ajustes.alcance_del_golpe:
		_tirar_al_jugador(Vector3.BACK if hacia.is_zero_approx() else hacia.normalized())


func _tirar_al_jugador(rumbo: Vector3) -> void:
	_jugador.derribar(rumbo * ajustes.empujon.x + Vector3.UP * ajustes.empujon.y)


## Con un destello, para que se vea aunque esté en el aire.
func _enrojecer() -> void:
	cara.gesto = Cara.Gesto.FURIOSO
	var ojos_rojos: BaseMaterial3D = cara.ojos_rojos
	var brillo := ojos_rojos.emission_energy_multiplier
	create_tween().tween_property(ojos_rojos, ^"emission_energy_multiplier", brillo, ajustes.salto_duracion * 1.5).from(brillo * 5.0)


func _avisar_de_las_vidas() -> void:
	vidas_cambiadas.emit(_furia.vidas(), ajustes.rondas * ajustes.bellotazos_por_ronda, ajustes.bellotazos_por_ronda)


func _avisar_de_las_vidas_del_personaje() -> void:
	vidas_del_personaje_cambiadas.emit(_furia.vidas_del_personaje(), ajustes.caidas_que_aguanta_el_jugador)


func _al_tirarlo() -> void:
	if _furia.tirar_al_personaje():
		_avisar_de_las_vidas_del_personaje()


func _reirse() -> void:
	risa.play()
	var saltitos := _tween_fisico()
	for i in CARCAJADAS:
		saltitos.tween_property(cuerpo, ^"position:y", SALTITO, ajustes.risa / CARCAJADAS / 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		saltitos.tween_property(cuerpo, ^"position:y", 0.0, ajustes.risa / CARCAJADAS / 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Se le caen alrededor, y las puede volver a coger.
func _quitarle_resina() -> void:
	var cuantas := _jugador.mochila.quitar(resina, ajustes.embestida_resina)
	herida.global_position = _jugador.global_position + Vector3.UP * 0.8
	for i in cuantas:
		Escondido.soltar.call_deferred(gota, herida, get_parent(), _jugador, _rumbo.rotated(Vector3.UP, TAU * (i + 0.5) / cuantas))


## Cae hacia el personaje, y dentro de la zona. Espera un momento a que el choque se apague, para que no se pose encima de él.
func _romper_colmillo() -> void:
	colmillo.hide()
	herida.global_position = colmillo.global_position
	var sitio := _sitio_para_caer([], false)
	var hacia := sitio if sitio.is_finite() else _jugador.global_position
	var desde := herida.global_position
	_esperar_y(0.05, func() -> void:
		herida.global_position = desde
		Escondido.soltar(trofeo, herida, get_parent(), _jugador, hacia - desde))


func _tirar(escena: PackedScene, sitio: Vector3) -> Proyectil:
	var nuevo: Proyectil = escena.instantiate()
	add_sibling(nuevo)
	nuevo.caer_en(sitio)
	return nuevo


## Mientras siga panza arriba, si una se gasta sin darle, cae otra.
func _tirar_bomba() -> void:
	if _furia.estado() != Furia.Estado.PANZA_ARRIBA:
		return
	var sitio := _sitio_para_caer([], false)
	if not sitio.is_finite():
		_esperar_y(0.5, _tirar_bomba)
		return
	_tirar(bomba, sitio).gastado.connect(_esperar_y.bind(1.0, _tirar_bomba))


## Entre él y el personaje, más o menos, para que baste con correr hacia él. Infinito si no encuentra ninguno.
func _sitio_para_caer(ocupados: Array[Vector3], encima_del_jugador: bool) -> Vector3:
	var hacia := _en_el_suelo(_jugador.global_position - global_position)
	if encima_del_jugador and hacia.length() >= ajustes.caen_a.x:
		var debajo := Vector3(_jugador.global_position.x, _sitio.y, _jugador.global_position.z)
		if _cabe(debajo, ocupados):
			return debajo
	var frente := Vector3.BACK if hacia.is_zero_approx() else hacia.normalized()
	for i in INTENTOS:
		var lado := frente.rotated(Vector3.UP, randf_range(-ABANICO, ABANICO))
		var sitio := Vector3(global_position.x, _sitio.y, global_position.z) + lado * randf_range(ajustes.caen_a.x, ajustes.caen_a.y)
		if _cabe(sitio, ocupados):
			return sitio
	return Vector3.INF


func _cabe(sitio: Vector3, ocupados: Array[Vector3]) -> bool:
	if not zona.has_point(Vector2(sitio.x, sitio.z)):
		return false
	for otro in ocupados:
		if otro.distance_to(sitio) < SEPARACION:
			return false
	var hueco := SphereShape3D.new()
	hueco.radius = HUECO
	var busca := PhysicsShapeQueryParameters3D.new()
	busca.shape = hueco
	# Un poco levantado, para que no cuente el suelo.
	busca.transform.origin = sitio + Vector3.UP * (HUECO + 0.1)
	busca.collision_mask = 1
	busca.exclude = [_jugador.get_rid(), get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(busca, 1).is_empty()


## Corre hacia donde estaba el personaje, y frena a tiempo para no salirse de la zona.
func _embestir(delta: float) -> void:
	var queda := minf(ajustes.embestida_largo - _recorrido, _hasta_el_borde())
	if queda <= LLEGADA:
		_furia.parar()
		return
	# Con el cuadrado, arranca y frena en los mismos metros aunque vaya más rápido.
	var prisa := _furia.prisa()
	var rapidez := move_toward(velocity.length(), ajustes.embestida_velocidad * prisa, ajustes.embestida_aceleracion * prisa ** 2 * delta)
	velocity = _rumbo * minf(rapidez, sqrt(2.0 * ajustes.embestida_freno * prisa ** 2 * queda))
	move_and_slide()
	_recorrido += get_position_delta().length()
	for i in get_slide_collision_count():
		var con := get_slide_collision(i)
		if con.get_collider() is Jugador:
			_tirar_al_jugador(_rumbo)
			_quitarle_resina()
			_furia.parar()
			return
		if con.get_normal().dot(_rumbo) < -DE_LLENO:
			_retumbar(0.6, false)
			_pisar()
			_furia.parar()
			return


## Lo que falta en línea recta para salirse de la zona.
func _hasta_el_borde() -> float:
	var hasta := INF
	for eje in 2:
		var va := _rumbo.x if eje == 0 else _rumbo.z
		var esta := global_position.x if eje == 0 else global_position.z
		if not is_zero_approx(va):
			hasta = minf(hasta, ((zona.end[eje] if va > 0.0 else zona.position[eje]) - esta) / va)
	return maxf(hasta, 0.0)


## Nunca el mismo, ni encima del personaje si puede ser.
func _otro_sitio() -> Vector3:
	var otros: Array[Vector3] = []
	for sitio in sitios:
		if sitio.distance_to(_sitio) > LLEGADA:
			otros.append(sitio)
	otros.shuffle()
	for sitio in otros:
		if sitio.distance_to(_jugador.global_position) > ajustes.alcance_del_golpe:
			return sitio
	return otros[0]


func _saltar(hasta: Vector3, altura: float, segundos: float, al_llegar: Callable) -> void:
	choque.set_deferred(&"disabled", true)
	animacion.play(&"lanzado", 0.1)
	_mirar_hacia(hasta)
	var desde := global_position
	var salto := _tween_fisico().set_speed_scale(_furia.prisa())
	salto.tween_method(func(avance: float) -> void:
		global_position = desde.lerp(hasta, avance) + Vector3.UP * 4.0 * altura * avance * (1.0 - avance), 0.0, 1.0, segundos)
	salto.tween_callback(al_llegar)
	_retumbar(0.7, true)


func _aterrizar() -> void:
	choque.disabled = false
	# Antes de pisar, para que pueda reírse si tira a alguien al caer.
	_furia.aterrizar()
	_avisar_de_las_vidas()
	_avisar_de_las_vidas_del_personaje()
	_retumbar(1.0, true)
	_pisar()


func _irse() -> void:
	huido.emit()
	queue_free()


func _deshacerse() -> void:
	set_physics_process(false)
	choque.disabled = true
	cuerpo.hide()
	animacion.stop()
	temblor.emit(1.0, ajustes.explosion_retumba)
	muerto.emit()
	hojas.soltar(Vector3.UP)
	await hojas.acabado
	queue_free()


func _aplastarse(cuanto: float) -> void:
	if _aplaste:
		_aplaste.kill()
	cuerpo.scale = Vector3(1.0 + cuanto * 0.6, 1.0 - cuanto, 1.0 + cuanto * 0.6)
	_aplaste = create_tween()
	_aplaste.tween_property(cuerpo, ^"scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# Un tween suyo, y no un temporizador del árbol, para que se pare con la zona.
func _esperar_y(segundos: float, que: Callable) -> void:
	var espera := _tween_fisico()
	espera.tween_interval(segundos)
	espera.tween_callback(que)


func _tween_fisico() -> Tween:
	return create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _mirar_hacia(punto: Vector3) -> void:
	var hacia := punto - global_position
	_giro = atan2(hacia.x, hacia.z)


func _en_el_suelo(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
