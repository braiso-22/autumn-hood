class_name Hielo
extends Juego
## Batalla en el hielo: a quien le da una bola de nieve se queda congelado, y así lo pueden empujar hasta el agua. Quien cae se queda fuera, y gana
## el último bando en pie. La pista se va rompiendo hasta que no queda nada, así que siempre se acaba.

## Con los pies más abajo que esto ya no hay quien vuelva.
const AL_AGUA := -0.35
## Lo cerca que hay que estar para empujar a un congelado, de centro a centro, y lo que se tienen que tocar dos bloques.
const PEGADO := 0.95
## Mientras no pase esto desde que lo empujaron, si cae, es cosa de quien lo empujó.
const CULPA := 2500

@export var pista: Pista
@export var bola: PackedScene
@export var bloque: PackedScene
@export var chapuzon: PackedScene
@export var caen_en: Node3D
@export_group("Bolas de nieve")
## Bolas a la vez por cada personaje, redondeando hacia arriba.
@export_range(0.1, 2.0, 0.05) var por_cabeza := 0.5
## Lo que tarda en caer otra desde que falta una: mínimo y máximo, en segundos.
@export var otra := Vector2(0.4, 1.3)
## No caen más cerca que esto de nadie ni de otra bola, si se puede.
@export_range(0.0, 5.0, 0.1, "suffix:m") var aparte := 1.6
@export_group("Congelados")
@export_range(0.5, 10.0, 0.1, "suffix:s") var congelado := 2.2
## Lo que tardan en poder volver a congelarlo desde que se suelta.
@export_range(0.0, 10.0, 0.1, "suffix:s") var a_salvo := 1.8
## Lo que lo empuja la bola que le da.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var con_la_bola := 1.5
## Lo rápido que se lo lleva quien anda contra él.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var con_el_cuerpo := 2.0
## Lo que se adelanta el final con cada patada, que resquebraja el bloque: si no, a patadas seguidas no se salvaría nadie.
@export_range(0.0, 5.0, 0.1, "suffix:s") var cada_patada := 0.7
## De una patada floja y de un castañazo.
@export var de_una_patada := Vector2(5.0, 7.0)
@export_group("Se rompe")
## Desde que se empieza hasta que se rompe el primer trozo.
@export_range(0.0, 120.0, 0.5, "suffix:s") var primer_trozo := 8.0
## Entre un trozo y el siguiente, al principio y al final.
@export var cada_cuanto := Vector2(3.6, 2.6)
@export_range(1, 12) var placas_por_trozo := 3
## Cuando queda menos que esto, la música se acelera.
@export_range(0.0, 1.0, 0.05) var se_pone_serio := 0.5

var _marcador: MarcadorDeVidas
var _bloques: Dictionary[Concursante, BloqueDeHielo] = {}
## Quién empujó por última vez a cada uno, y cuándo.
var _empujado_por: Dictionary[Concursante, Concursante] = {}
var _empujado_a_las: Dictionary[Concursante, int] = {}
var _para_romper := 0.0


func preparar(quienes: Array[Concursante], nivel: AjustesNpc) -> void:
	super(quienes, nivel)
	_para_romper = primer_trozo
	for cada in concursantes:
		cada.puede_patear_a(concursantes.filter(cada.es_rival), concursantes)
		cada.golpeable.monitorable = true
		cada.golpeable.golpeado.connect(_al_recibir_patada.bind(cada))
		(cada.jugador.get_node(^"Patada") as Patada).da.connect(_al_patear.bind(cada))
		var suyo: BloqueDeHielo = bloque.instantiate()
		cada.jugador.add_child(suyo)
		suyo.roto.connect(cada.ponerse_a_salvo.bind(a_salvo))
		_bloques[cada] = suyo


func nuevo_marcador(bandos: int) -> Marcador:
	var de_quien: Array[int] = []
	de_quien.assign(concursantes.map(func(c: Concursante) -> int: return c.datos.bando))
	_marcador = MarcadorDeVidas.new(bandos, de_quien, 1)
	return _marcador


func apremia() -> bool:
	return pista.queda() < se_pone_serio


## En corro, cada bando junto.
func colocar() -> void:
	var orden := concursantes.duplicate()
	orden.sort_custom(func(a: Concursante, b: Concursante) -> bool: return a.datos.bando < b.datos.bando)
	for i in orden.size():
		_poner(orden[i], Vector2.LEFT.rotated(TAU * i / orden.size()) * pista.medidas * 0.5, Vector2.ZERO)


func empezar() -> void:
	super()
	for i in ceili(concursantes.size() * por_cabeza):
		_soltar()


func parar() -> void:
	super()
	for cada in bolas():
		cada.proyectil.desaparecer()
	for cada in concursantes:
		if not cada.fuera():
			_bloques[cada].romper()


func bolas() -> Array[ProyectilConDueno]:
	var suyas: Array[ProyectilConDueno] = []
	for suelta in caen_en.get_children():
		if not suelta.is_queued_for_deletion():
			suyas.append(suelta.get_node(^"Dueno"))
	return suyas


func _physics_process(delta: float) -> void:
	super(delta)
	_mirar_que_bolas_caen()
	_mirar_quien_cae()
	if not _en_marcha:
		return
	_empujar_congelados()
	_para_romper -= delta
	if _para_romper <= 0.0:
		_para_romper = lerpf(cada_cuanto.y, cada_cuanto.x, pista.queda())
		pista.agrietar(placas_por_trozo)


func _nuevo_cerebro(quien: Concursante, nivel: AjustesNpc) -> Cerebro:
	return CerebroDeHielo.new(quien, nivel, self)


func _soltar() -> void:
	if not _en_marcha:
		return
	var nueva: Proyectil = bola.instantiate()
	caen_en.add_child(nueva)
	nueva.caer_en(_sitio_libre())
	nueva.gastado.connect(_reponer)
	nueva.cae_encima.connect(_al_caerle_encima.bind(nueva))
	(nueva.get_node(^"Dueno") as ProyectilConDueno).alcanza.connect(_al_alcanzar)


func _reponer() -> void:
	var espera := create_tween()
	espera.tween_interval(randf_range(otra.x, otra.y))
	espera.tween_callback(_soltar)


func _sitio_libre() -> Vector3:
	var sitio := Vector3.ZERO
	for intento in 12:
		var punto := pista.sitio_al_azar()
		sitio = Vector3(punto.x, 0.0, punto.y)
		var cerca := func(nodo: Node3D) -> bool: return Vector2(nodo.global_position.x, nodo.global_position.z).distance_to(punto) < aparte
		if not concursantes.any(func(c: Concursante) -> bool: return cerca.call(c.jugador)) and not caen_en.get_children().any(cerca):
			break
	return sitio


func _al_patear(objetivo: Golpeable, quien: Concursante) -> void:
	var rival := Concursante.de(objetivo)
	if rival:
		if rival.jugador.congelado():
			_culpar(quien, rival)
	elif objetivo.get_parent() is Proyectil:
		(objetivo.get_parent().get_node(^"Dueno") as ProyectilConDueno).poner(quien)


func _al_recibir_patada(impulso: Vector3, fuerte: bool, quien: Concursante) -> void:
	if not quien.jugador.congelado():
		quien.cansar()
		return
	impulso.y = 0.0
	quien.jugador.empujar(impulso.normalized() * (de_una_patada.y if fuerte else de_una_patada.x))
	_bloques[quien].resquebrajar(cada_patada)


func _al_alcanzar(victima: Concursante, autor: Concursante, rumbo: Vector3) -> void:
	_congelar(victima)
	victima.jugador.empujar(rumbo * con_la_bola)
	_culpar(autor, victima)


func _al_caerle_encima(jugador: Jugador, cual: Proyectil) -> void:
	cual.romper.call_deferred()
	var quien := Concursante.de(jugador)
	if quien and not quien.a_salvo():
		_congelar(quien)


func _congelar(quien: Concursante) -> void:
	if not _en_marcha or quien.fuera():
		return
	_bloques[quien].encerrar(congelado)
	quien.vibracion.recibir_patada()


func _culpar(quien: Concursante, a: Concursante) -> void:
	_empujado_por[a] = quien
	_empujado_a_las[a] = Time.get_ticks_msec()


## Con el cuerpo: quien anda contra un congelado se lo lleva por delante, a su paso. Y un bloque que choca con otro le pasa el empujón.
func _empujar_congelados() -> void:
	for quieto in concursantes:
		if quieto.fuera() or not quieto.jugador.congelado():
			continue
		for otro in concursantes:
			if otro == quieto or otro.fuera():
				continue
			var hacia := quieto.sitio() - otro.sitio()
			hacia.y = 0.0
			if hacia.length() > PEGADO or hacia.is_zero_approx():
				continue
			var rumbo := hacia.normalized()
			if otro.jugador.congelado():
				var golpe := otro.jugador.velocity.dot(rumbo)
				if golpe > quieto.jugador.velocity.dot(rumbo) + 0.5:
					quieto.jugador.empujar(rumbo * golpe)
					otro.jugador.velocity -= rumbo * golpe * 0.8
				continue
			var quiere := otro.jugador.manejo.rumbo().dot(Vector2(rumbo.x, rumbo.z))
			if quiere > 0.2:
				quieto.jugador.empujar(rumbo * con_el_cuerpo * quiere)
				if otro.es_rival(quieto):
					_culpar(otro, quieto)
			otro.jugador.frenar_hacia(rumbo, maxf(quieto.jugador.velocity.dot(rumbo), 0.0))


func _mirar_que_bolas_caen() -> void:
	for cada in bolas():
		if cada.viva() and cada.sitio().y < AL_AGUA:
			_salpicar(cada.sitio(), 0.6)
			cada.proyectil.desaparecer()


## De uno en uno, el que más se haya hundido primero: así, si caen los últimos a la vez, siempre queda alguien que gana.
func _mirar_quien_cae() -> void:
	var caen := concursantes.filter(func(c: Concursante) -> bool: return not c.fuera() and c.sitio().y < AL_AGUA)
	caen.sort_custom(func(a: Concursante, b: Concursante) -> bool: return a.sitio().y < b.sitio().y)
	for cada: Concursante in caen:
		_salpicar(cada.sitio(), 1.0)
		if not _en_marcha or _marcador.gana() >= 0:
			_devolver_al_hielo(cada)
			continue
		var quedan_fuera: Array[int] = [concursantes.find(cada)]
		_marcador.quitar_vida(quedan_fuera)
		cada.quejido.play()
		cada.jugador.ocupar()
		cada.retirarse()
		novedad.emit(_como_ha_caido(cada))


func _como_ha_caido(quien: Concursante) -> String:
	var culpable: Concursante = _empujado_por.get(quien)
	if culpable and Time.get_ticks_msec() - _empujado_a_las[quien] < CULPA + (int(congelado * 1000.0) if quien.jugador.congelado() else 0):
		culpable.vibracion.celebrar()
		return "%s tira al agua a %s" % [culpable.datos.nombre, quien.datos.nombre]
	return "%s se cae al agua" % quien.datos.nombre


## Ya se ha acabado, y quien gana no puede acabar en el agua.
func _devolver_al_hielo(quien: Concursante) -> void:
	_bloques[quien].romper()
	var donde := pista.sitio_seguro()
	quien.jugador.colocar(Vector3(donde.x, 0.05, donde.y), 0.0)


func _salpicar(donde: Vector3, cuanto: float) -> void:
	var nuevo: Chapuzon = chapuzon.instantiate()
	add_child(nuevo)
	nuevo.global_position = Vector3(donde.x, AL_AGUA, donde.z)
	nuevo.salpicar(cuanto)
