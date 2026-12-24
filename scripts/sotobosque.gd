@tool
class_name Sotobosque
extends Node3D
## Arbustos que llenan el suelo del bosque, por fuera del borde del claro.
## Salen a manchas, más grandes cuanto más adentro, y respetan los troncos y las rocas.

const INTENTOS_POR_METRO := 6.0

@export var borde: Path3D
## Se eligen al azar; repetir uno hace que salga más.
@export var arbustos: Array[PackedScene] = []
## Fuera de este rectángulo no se planta. Por delante no hace falta: la cámara no llega a verlo.
@export var zona := Rect2(-30, -14, 60, 38)
## A qué distancia del borde empieza y acaba el sotobosque, en metros.
@export var franja := Vector2(1.3, 10.0)
## Tamaño junto al claro y al fondo del bosque.
@export var escala := Vector2(0.9, 1.8)
## Cuánto cambia el tamaño de un arbusto a otro.
@export_range(0.0, 0.9, 0.05) var variacion := 0.3
## Distancia entre arbustos de tamaño 1.
@export_range(0.2, 5.0, 0.05, "suffix:m") var separacion := 0.95
## Parte del suelo que se queda sin arbustos, en claros irregulares.
@export_range(0.0, 1.0, 0.05) var calvas := 0.25
@export var semilla := 9
@export_group("Lo que hay que respetar")
@export var arboles: Node3D
@export_range(0.0, 5.0, 0.05, "suffix:m") var hueco_del_tronco := 0.7
@export var rocas: Array[Node3D] = []
## Donde no se planta nada, como un camino.
@export var despejado: Array[Rect2] = []


func _ready() -> void:
	_plantar()
	if Engine.is_editor_hint():
		borde.curve_changed.connect(_plantar)


func _plantar() -> void:
	for arbusto in get_children():
		arbusto.free()
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var manchas := FastNoiseLite.new()
	manchas.seed = semilla
	manchas.frequency = 0.16
	var curva := borde.curve
	var claro := PackedVector2Array()
	for p in curva.get_baked_points():
		claro.append(Vector2(p.x, p.z))
	## Círculos ocupados: x, z y radio.
	var ocupado := _obstaculos()
	for i in int(zona.get_area() * INTENTOS_POR_METRO):
		var sitio := zona.position + Vector2(azar.randf(), azar.randf()) * zona.size
		var giro := azar.randf() * TAU
		var cambio := azar.randf_range(1.0 - variacion, 1.0 + variacion)
		var cual := azar.randi() % arbustos.size()
		if manchas.get_noise_2dv(sitio) * 0.5 + 0.5 < calvas or Geometry2D.is_point_in_polygon(sitio, claro) or _despejado_en(sitio):
			continue
		var punto := Vector3(sitio.x, 0.0, sitio.y)
		var lejos := punto.distance_to(curva.get_closest_point(punto))
		if lejos < franja.x or lejos > franja.y:
			continue
		var tamano := lerpf(escala.x, escala.y, inverse_lerp(franja.x, franja.y, lejos)) * cambio
		var radio := separacion * tamano / 2.0
		if _choca(sitio, radio, ocupado):
			continue
		ocupado.append(Vector3(sitio.x, sitio.y, radio))
		var arbusto: Node3D = arbustos[cual].instantiate()
		arbusto.position = punto
		arbusto.rotation.y = giro
		arbusto.scale = Vector3.ONE * tamano
		add_child(arbusto)


func _despejado_en(sitio: Vector2) -> bool:
	return despejado.any(func(r: Rect2) -> bool: return r.has_point(sitio))


func _choca(sitio: Vector2, radio: float, ocupado: Array[Vector3]) -> bool:
	for o in ocupado:
		if sitio.distance_squared_to(Vector2(o.x, o.y)) < (radio + o.z) ** 2:
			return true
	return false


func _obstaculos() -> Array[Vector3]:
	var circulos: Array[Vector3] = []
	for arbol: Node3D in arboles.get_children():
		circulos.append(Vector3(arbol.position.x, arbol.position.z, hueco_del_tronco * arbol.scale.x))
	for grupo in rocas:
		for roca: Node3D in grupo.get_children():
			var malla: MeshInstance3D = roca.find_children("*", "MeshInstance3D", true, false)[0]
			var tamano := malla.get_aabb().size
			circulos.append(Vector3(roca.position.x, roca.position.z, minf(tamano.x, tamano.z) * 0.4 * roca.scale.x))
	return circulos
