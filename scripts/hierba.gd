@tool
class_name Hierba
extends Node3D
## Césped repartido al azar en un rectángulo, por trozos para no dibujar los que quedan fuera de la cámara.

const TROZO := 6.0

@export var material: Material
@export var zona := Rect2(-18, -14, 36, 30)
@export_range(0, 400, 1, "suffix:briznas/m²") var densidad := 200
## Alto de las briznas: mínimo y máximo, en metros.
@export var alto := Vector2(0.07, 0.14)
@export var semilla := 3
## Metros en los que se va aclarando al acercarse a los lados y al fondo, para que no se vea dónde acaba.
## Por delante no hace falta: la cámara nunca llega a ver ese borde.
@export var difuminado := 8.0
@export_group("Sin hierba")
@export var rectangulos: Array[Rect2] = []
@export var losas: Array[Vector2] = []
## Media anchura y medio fondo de cada losa.
@export var tamano_losa := Vector2(0.48, 0.32)


func _ready() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var brizna := _crear_brizna()
	var y := zona.position.y
	while y < zona.end.y:
		var x := zona.position.x
		while x < zona.end.x:
			_plantar(Rect2(x, y, TROZO, TROZO).intersection(zona), brizna, azar)
			x += TROZO
		y += TROZO


func _plantar(trozo: Rect2, brizna: Mesh, azar: RandomNumberGenerator) -> void:
	var centro := trozo.get_center()
	var briznas: Array[Transform3D] = []
	# Solo los que lo tocan: con muchos, mirarlos todos en cada brizna tardaría demasiado.
	var pelados := rectangulos.filter(func(r: Rect2) -> bool: return r.intersects(trozo))
	for i in int(trozo.get_area() * densidad):
		var p := Vector2(azar.randf_range(trozo.position.x, trozo.end.x), azar.randf_range(trozo.position.y, trozo.end.y))
		if azar.randf() > _espesor(p) or not _es_libre(p, pelados):
			continue
		var base := Basis(Vector3.UP, azar.randf() * TAU).scaled_local(Vector3(1.4, azar.randf_range(alto.x, alto.y), 1.4))
		briznas.append(Transform3D(base, Vector3(p.x - centro.x, 0.0, p.y - centro.y)))
	if briznas.is_empty():
		return
	var multimalla := MultiMesh.new()
	multimalla.transform_format = MultiMesh.TRANSFORM_3D
	multimalla.mesh = brizna
	multimalla.instance_count = briznas.size()
	for i in briznas.size():
		multimalla.set_instance_transform(i, briznas[i])
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = multimalla
	nodo.material_override = material
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.position = Vector3(centro.x, 0.0, centro.y)
	add_child(nodo)


## 1 donde la hierba crece entera y 0 en el borde.
func _espesor(p: Vector2) -> float:
	var al_borde := minf(minf(p.x - zona.position.x, zona.end.x - p.x), p.y - zona.position.y)
	return smoothstep(0.0, maxf(difuminado, 0.001), al_borde)


func _es_libre(p: Vector2, pelados: Array[Rect2]) -> bool:
	for r in pelados:
		if r.has_point(p):
			return false
	for l in losas:
		if ((p - l) / tamano_losa).length_squared() < 1.0:
			return false
	return true


## Hoja de 1 m de alto que se estrecha hacia la punta; UV.y es la altura, que usa el viento del shader.
func _crear_brizna() -> ArrayMesh:
	var puntos: Array[Vector3] = []
	for fila: Vector2 in [Vector2(0.0, 1.0), Vector2(0.4, 0.85), Vector2(0.75, 0.5)]:
		for lado: float in [-1.0, 1.0]:
			puntos.append(Vector3(lado * 0.022 * fila.y, fila.x, fila.x * fila.x * 0.05))
	puntos.append(Vector3(0.0, 1.0, 0.05))
	var malla := SurfaceTool.new()
	malla.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in [0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4, 4, 5, 6]:
		malla.set_normal(Vector3.UP)
		malla.set_uv(Vector2(0.0, puntos[i].y))
		malla.add_vertex(puntos[i])
	malla.index()
	return malla.commit()
