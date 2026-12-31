class_name JuegoConBombas
extends Juego
## Lo que comparten los juegos de bombas: caen del cielo en un claro, y las que explotan solas empujan a quien esté cerca, sea de quien sea.
## Una patada a un rival lo deja cansado.

@export var bomba: PackedScene
@export var caen_en: Node3D
## El claro donde caen: media anchura y medio fondo.
@export var claro := Vector2(7.6, 4.8)
## Lo que lanza a quien esté pegado a la que explota sola, hacia atrás y hacia arriba. Va a menos hasta la mitad en el borde.
@export var onda := Vector2(10.0, 3.8)
## Lo que tarda en poder volver a recibir desde que le dan. Más que lo que tarda en levantarse.
@export_range(0.0, 10.0, 0.1, "suffix:s") var a_salvo := 2.2


func preparar(quienes: Array[Concursante], nivel: AjustesNpc) -> void:
	super(quienes, nivel)
	for cada in concursantes:
		cada.puede_patear_a(concursantes.filter(cada.es_rival), concursantes)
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


## Las que quedan se van sin estallar, y así no estropean la celebración.
func parar() -> void:
	super()
	for cada in bombas():
		cada.proyectil.desaparecer()


func bombas() -> Array[ProyectilConDueno]:
	var suyas: Array[ProyectilConDueno] = []
	for suelta in caen_en.get_children():
		if not suelta.is_queued_for_deletion():
			suyas.append(suelta.get_node(^"Dueno"))
	return suyas


func _tirar(sitio: Vector3) -> Proyectil:
	var nueva: Proyectil = bomba.instantiate()
	caen_en.add_child(nueva)
	nueva.caer_en(sitio)
	(nueva.get_node(^"CuentaAtras") as CuentaAtras).estalla.connect(_al_estallar)
	return nueva


func _al_azar() -> Vector3:
	var punto := Vector2.RIGHT.rotated(randf() * TAU) * sqrt(randf()) * claro
	return Vector3(punto.x, 0.0, punto.y)


func _al_patear(objetivo: Golpeable, _quien: Concursante) -> void:
	var rival := Concursante.de(objetivo)
	if rival:
		rival.cansar()


func _al_estallar(sitio: Vector3, radio: float) -> void:
	if not _en_marcha:
		return
	var pillados: Array[Concursante] = []
	for cada in concursantes:
		var hacia := cada.sitio() - sitio
		hacia.y = 0.0
		if cada.a_salvo() or cada.fuera() or hacia.length() > radio:
			continue
		var rumbo := Vector3.BACK.rotated(Vector3.UP, randf() * TAU) if hacia.is_zero_approx() else hacia.normalized()
		var fuerza := lerpf(1.0, 0.5, hacia.length() / radio)
		cada.volar((rumbo * onda.x + Vector3.UP * onda.y) * fuerza)
		cada.ponerse_a_salvo(a_salvo)
		pillados.append(cada)
	if not pillados.is_empty():
		_al_pillar(pillados)


## A todos los que ha empujado la misma bomba.
func _al_pillar(_a_quienes: Array[Concursante]) -> void:
	pass
