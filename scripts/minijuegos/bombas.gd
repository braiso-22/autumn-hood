class_name Bombas
extends JuegoConBombas
## Pilla pilla con bombas: quien le manda una de una patada a un rival se lleva un punto. La que nadie aprovecha explota sola, y no es punto
## para nadie.

## Bombas a la vez por cada personaje, redondeando hacia arriba.
@export_range(0.1, 2.0, 0.05) var por_cabeza := 1.5
## Las que hay aunque jueguen pocos.
@export_range(1, 12) var al_menos := 5
## Lo que tarda en caer otra desde que falta una: mínimo y máximo, en segundos.
@export var otra := Vector2(0.1, 0.5)
## No caen más cerca que esto de nadie ni de otra bomba, si se puede.
@export_range(0.0, 5.0, 0.1, "suffix:m") var aparte := 1.8
## Lo que lanza a quien le da, hacia atrás y hacia arriba.
@export var empujon := Vector2(6.5, 3.0)


func empezar() -> void:
	super()
	for i in maxi(ceili(concursantes.size() * por_cabeza), al_menos):
		_soltar()


func _nuevo_cerebro(quien: Concursante, nivel: AjustesNpc) -> Cerebro:
	return CerebroDeBombas.new(quien, nivel, self)


func _soltar() -> void:
	if not _en_marcha:
		return
	var nueva := _tirar(_sitio_libre())
	nueva.gastado.connect(_reponer)
	(nueva.get_node(^"Dueno") as ProyectilConDueno).alcanza.connect(_al_alcanzar)


func _reponer() -> void:
	var espera := create_tween()
	espera.tween_interval(randf_range(otra.x, otra.y))
	espera.tween_callback(_soltar)


func _sitio_libre() -> Vector3:
	var sitio := Vector3.ZERO
	for intento in 12:
		sitio = _al_azar()
		var cerca := func(nodo: Node3D) -> bool: return Vector2(nodo.global_position.x - sitio.x, nodo.global_position.z - sitio.z).length() < aparte
		if not concursantes.any(func(c: Concursante) -> bool: return cerca.call(c.jugador)) and not caen_en.get_children().any(cerca):
			break
	return sitio


func _al_patear(objetivo: Golpeable, quien: Concursante) -> void:
	super(objetivo, quien)
	if objetivo.get_parent() is Proyectil:
		(objetivo.get_parent().get_node(^"Dueno") as ProyectilConDueno).poner(quien)


func _al_alcanzar(victima: Concursante, autor: Concursante, rumbo: Vector3) -> void:
	victima.volar(rumbo * empujon.x + Vector3.UP * empujon.y)
	victima.ponerse_a_salvo(a_salvo)
	if _en_marcha:
		punto.emit(autor.datos.bando, autor, "%s ha cazado a %s" % [autor.datos.nombre, victima.datos.nombre])
