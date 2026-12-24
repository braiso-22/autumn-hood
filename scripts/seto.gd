@tool
class_name Seto
extends Node3D
## Hilera de arbustos justo por fuera del borde, para que se vea hasta dónde se puede caminar.
## Se planta siguiendo la curva: si cambia la forma del claro, los arbustos van con ella.

@export var borde: Path3D
## Se eligen al azar; repetir uno hace que salga más.
@export var arbustos: Array[PackedScene] = []
@export_range(0.2, 5.0, 0.05, "suffix:m") var separacion := 0.6
## Radio de un arbusto sin escalar: su hoja más cercana queda en el borde.
@export var radio := 0.5
## Tamaño mínimo y máximo. Por delante no pueden ser altos o taparían al personaje.
@export var escala := Vector2(0.75, 1.3)
## Cuánto se separa del borde como mucho, para que la hilera no parezca recortada.
@export var desorden := 0.2
## Probabilidad de que haya otro arbusto suelto por detrás, entre los árboles.
@export_range(0.0, 1.0, 0.05) var sueltos := 0.4
## A qué distancia del borde salen los sueltos: mínima y máxima, en metros.
@export var zona_de_sueltos := Vector2(1.0, 2.2)
## Donde no se planta nada, en metros de la escena: x y z. Para que se vea que el camino sigue aunque no se pueda pasar.
@export var despejado: Array[Rect2] = []
@export var semilla := 5


func _ready() -> void:
	_plantar()
	if Engine.is_editor_hint():
		borde.curve_changed.connect(_plantar)


func _plantar() -> void:
	for arbusto in get_children():
		arbusto.free()
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var curva := borde.curve
	var largo := curva.get_baked_length()
	var cuantos := roundi(largo / separacion)
	var hacia_fuera := _lado_de_fuera(curva)
	for i in cuantos:
		var avance := largo * i / cuantos
		var punto := curva.sample_baked(avance)
		var direccion := curva.sample_baked(fposmod(avance + 0.1, largo)) - curva.sample_baked(fposmod(avance - 0.1, largo))
		var fuera := direccion.normalized().cross(Vector3.UP) * hacia_fuera
		var tamano := azar.randf_range(escala.x, escala.y)
		_poner(punto + fuera * (radio * tamano + azar.randf() * desorden), tamano, azar)
		if azar.randf() < sueltos:
			_poner(punto + fuera * azar.randf_range(zona_de_sueltos.x, zona_de_sueltos.y), azar.randf_range(escala.x, escala.y), azar)


func _poner(donde: Vector3, tamano: float, azar: RandomNumberGenerator) -> void:
	var arbusto: Node3D = arbustos[azar.randi() % arbustos.size()].instantiate()
	arbusto.position = donde
	arbusto.rotation.y = azar.randf() * TAU
	arbusto.scale = Vector3.ONE * tamano
	if despejado.any(func(r: Rect2) -> bool: return r.has_point(Vector2(donde.x, donde.z))):
		arbusto.free()
		return
	add_child(arbusto)


## 1 o -1 según el sentido en que esté dibujada la curva.
func _lado_de_fuera(curva: Curve3D) -> float:
	var contorno := PackedVector2Array()
	for p in curva.get_baked_points():
		contorno.append(Vector2(p.x, p.z))
	return 1.0 if Geometry2D.is_polygon_clockwise(contorno) else -1.0
