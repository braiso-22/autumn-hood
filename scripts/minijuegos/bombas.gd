class_name Bombas
extends Juego
## Pilla pilla con bombas: caen del cielo, y quien se la manda de una patada a un rival se lleva un punto. Una patada a un rival lo deja cansado.

@export var bomba: PackedScene
@export var caen_en: Node3D
## El claro donde caen: media anchura y medio fondo.
@export var claro := Vector2(7.6, 4.8)
## Bombas a la vez por cada personaje, redondeando hacia arriba.
@export_range(0.1, 2.0, 0.05) var por_cabeza := 0.6
## Lo que tarda en caer otra desde que falta una: mínimo y máximo, en segundos.
@export var otra := Vector2(0.4, 1.4)
## No caen más cerca que esto de nadie ni de otra bomba, si se puede.
@export_range(0.0, 5.0, 0.1, "suffix:m") var aparte := 1.8
## Lo que lanza a quien le da, hacia atrás y hacia arriba.
@export var empujon := Vector2(6.5, 3.0)
## Lo que tarda en poder volver a recibir desde que le dan. Más que lo que tarda en levantarse.
@export_range(0.0, 10.0, 0.1, "suffix:s") var a_salvo := 2.2


func preparar(quienes: Array[Concursante], nivel: AjustesNpc) -> void:
	super(quienes, nivel)
	for cada in concursantes:
		var rivales := concursantes.filter(cada.es_rival)
		cada.puede_patear_a(rivales, concursantes)
		cada.golpeable.monitorable = true
		(cada.jugador.get_node(^"Patada") as Patada).da.connect(_al_patear.bind(cada))


## En corro, cada bando junto.
func colocar() -> void:
	super()
	for suelta in caen_en.get_children():
		suelta.queue_free()
	var orden := concursantes.duplicate()
	orden.sort_custom(func(a: Concursante, b: Concursante) -> bool: return a.datos.bando < b.datos.bando)
	for i in orden.size():
		var sitio := Vector2.LEFT.rotated(TAU * i / orden.size()) * claro * 0.72
		_poner(orden[i], sitio, Vector2.ZERO)


func empezar() -> void:
	super()
	for i in ceili(concursantes.size() * por_cabeza):
		_soltar()


func bombas() -> Array[BombaConDueno]:
	var suyas: Array[BombaConDueno] = []
	for suelta in caen_en.get_children():
		if not suelta.is_queued_for_deletion():
			suyas.append(suelta.get_node(^"Dueno"))
	return suyas


func _nuevo_cerebro(quien: Concursante, nivel: AjustesNpc) -> Cerebro:
	return CerebroDeBombas.new(quien, nivel, self)


func _soltar() -> void:
	if not _en_marcha:
		return
	var nueva: Proyectil = bomba.instantiate()
	caen_en.add_child(nueva)
	nueva.caer_en(_sitio_libre())
	nueva.gastado.connect(_reponer)
	(nueva.get_node(^"Dueno") as BombaConDueno).alcanza.connect(_al_alcanzar)


func _reponer() -> void:
	var espera := create_tween()
	espera.tween_interval(randf_range(otra.x, otra.y))
	espera.tween_callback(_soltar)


func _sitio_libre() -> Vector3:
	var sitio := Vector3.ZERO
	for intento in 12:
		var al_azar := Vector2.RIGHT.rotated(randf() * TAU) * sqrt(randf()) * claro
		sitio = Vector3(al_azar.x, 0.0, al_azar.y)
		var cerca := func(nodo: Node3D) -> bool: return Vector2(nodo.global_position.x, nodo.global_position.z).distance_to(al_azar) < aparte
		if not concursantes.any(func(c: Concursante) -> bool: return cerca.call(c.jugador)) and not caen_en.get_children().any(cerca):
			break
	return sitio


func _al_patear(objetivo: Golpeable, quien: Concursante) -> void:
	var rival := Concursante.de(objetivo)
	if rival:
		rival.cansar()
	elif objetivo.get_parent() is Proyectil:
		(objetivo.get_parent().get_node(^"Dueno") as BombaConDueno).poner(quien)


func _al_alcanzar(victima: Concursante, autor: Concursante, rumbo: Vector3) -> void:
	victima.volar(rumbo * empujon.x + Vector3.UP * empujon.y)
	victima.ponerse_a_salvo(a_salvo)
	if _en_marcha:
		punto.emit(autor.datos.bando, autor, "%s ha cazado a %s" % [autor.datos.nombre, victima.datos.nombre])
