class_name Desbandada
extends Node3D
## Los castañitos que quedaban se van del bosque: crujen unos matorrales y de cada uno sale uno volando hacia lo oscuro.
## El último se para a mirar al personaje. Mientras tanto no se puede jugar: la cámara se acerca a verlo y luego vuelve.

@export var volador: PackedScene
@export var jugador: Jugador
@export var camara: CamaraSeguimiento
## Desde donde se ve a todos, y más cerca, para ver al último.
@export var plano: Node3D
@export var plano_del_ultimo: Node3D
## De donde cuelgan los matorrales, uno por hijo.
@export var matorrales: Node3D
## Sale uno del matorral más cercano a cada una, en este orden.
@export var salidas: Array[Marker3D] = []
## Por donde se meten en lo oscuro, y a la altura a la que se para el último. Pasan por ahí y siguen hasta el fondo.
@export var entrada: Marker3D
@export var fondo: Marker3D
## Lo que se separan entre ellos al entrar.
@export_range(0.0, 5.0, 0.05, "suffix:m") var anchura := 1.1
## Lo que se acercan al personaje mientras cruzan el claro.
@export_range(0.0, 10.0, 0.1, "suffix:m") var rodeo := 3.5
## Lo que suben al despegar.
@export_range(0.5, 5.0, 0.05, "suffix:m") var altura := 1.6
@export_group("Tiempos")
## Desde que se le mata hasta que se mueve la cámara, para ver la explosión.
@export_range(0.0, 20.0, 0.1, "suffix:s") var antes_de_acercarse := 2.0
@export_range(0.1, 10.0, 0.1, "suffix:s") var al_acercarse := 2.2
@export_range(0.1, 10.0, 0.1, "suffix:s") var al_ultimo := 3.5
## Desde que el último deja de mirar hasta que la cámara vuelve.
@export_range(0.0, 10.0, 0.1, "suffix:s") var al_irse := 1.4
@export_range(0.1, 10.0, 0.1, "suffix:s") var al_volver := 1.8
## Desde que se le mata hasta que cruje el primero. Incluye lo que retumba la explosión.
@export_range(0.0, 20.0, 0.1, "suffix:s") var silencio := 3.6
## Lo que pasa entre el primero y el segundo, y entre los demás.
@export_range(0.0, 10.0, 0.05, "suffix:s") var tras_el_primero := 1.3
@export_range(0.0, 10.0, 0.05, "suffix:s") var entre_los_demas := 0.45
@export_range(0.0, 10.0, 0.05, "suffix:s") var antes_del_ultimo := 1.6

func empezar() -> void:
	jugador.ocupar()
	jugador.mirar_hacia(entrada.global_position)
	var toma := _paso_a_paso()
	toma.tween_interval(antes_de_acercarse)
	toma.tween_callback(camara.ver_desde.bind(plano, al_acercarse))
	var paso := _paso_a_paso()
	paso.tween_interval(silencio)
	for i in salidas.size():
		if i == 1:
			paso.tween_interval(tras_el_primero)
		elif i > 1:
			paso.tween_interval(antes_del_ultimo if i == salidas.size() - 1 else entre_los_demas)
		paso.tween_callback(_sacar.bind(i))
	paso.tween_callback(camara.ver_desde.bind(plano_del_ultimo, al_ultimo))


func _acabar() -> void:
	var paso := _paso_a_paso()
	paso.tween_interval(al_irse)
	paso.tween_callback(camara.volver.bind(al_volver))
	paso.tween_interval(al_volver)
	paso.tween_callback(jugador.liberar)


func _sacar(cual: int) -> void:
	var mata := _matorral_junto_a(salidas[cual].global_position)
	var nuevo: Volador = volador.instantiate()
	add_child(nuevo)
	_agitar(mata, nuevo.agitado)
	var ultimo := cual == salidas.size() - 1
	var aparte := 0.0 if ultimo else (fposmod(cual * 0.618, 1.0) - 0.5) * 2.0 * anchura
	var camino := _camino_desde(mata.global_position, aparte)
	if ultimo:
		nuevo.ya_ha_mirado.connect(_acabar)
		nuevo.irse(camino, camino.get_closest_offset(entrada.global_position), jugador)
	else:
		nuevo.irse(camino)


func _matorral_junto_a(sitio: Vector3) -> Node3D:
	var cerca: Node3D
	for mata: Node3D in matorrales.get_children():
		if not cerca or mata.global_position.distance_squared_to(sitio) < cerca.global_position.distance_squared_to(sitio):
			cerca = mata
	return cerca


## Sube, cruza el claro en curva y se mete recto en lo oscuro.
func _camino_desde(mata: Vector3, aparte: float) -> Curve3D:
	var lado := Vector3(aparte, aparte * 0.25, 0.0)
	var paso := entrada.global_position + lado
	var final := fondo.global_position + lado
	var recto := (final - paso).normalized()
	var camino := Curve3D.new()
	camino.add_point(mata + Vector3.UP * 0.3, Vector3.ZERO, Vector3.UP * altura)
	var medio := Vector3(lerpf(mata.x, paso.x, 0.5), mata.y + altura, maxf(mata.z, paso.z) + rodeo)
	var cruza := Vector3(paso.x - mata.x, 0.0, 0.0) * 0.22
	camino.add_point(medio, -cruza, cruza)
	camino.add_point(paso, -recto * rodeo * 0.6, recto * 2.0)
	camino.add_point(final)
	return camino


func _agitar(mata: Node3D, segundos: float) -> void:
	var quieta := mata.rotation
	var meneo := _paso_a_paso()
	meneo.tween_method(func(u: float) -> void:
		mata.rotation = quieta + Vector3(sin(u * 31.0), 0.0, cos(u * 27.0)) * 0.13 * (1.0 - u) * minf(u * 8.0, 1.0),
		0.0, 1.0, segundos * 2.5)
	meneo.tween_property(mata, ^"rotation", quieta, 0.0)


func _paso_a_paso() -> Tween:
	return create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
