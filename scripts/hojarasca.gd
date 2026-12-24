@tool
class_name Hojarasca
extends Node3D
## Hojas secas caídas por el suelo, repartidas al azar en un rectángulo.

@export var material: Material
@export var zona := Rect2(-2, -10, 4, 20)
@export_range(0.0, 100.0, 0.5, "suffix:hojas/m²") var densidad := 12.0
## Largo de una hoja: mínimo y máximo, en metros.
@export var largo := Vector2(0.12, 0.2)
@export var colores: Array[Color] = [Color("a8552b"), Color("d08a2e"), Color("8c3b2e"), Color("d9a441"), Color("6b4226")]
@export var semilla := 11


func _ready() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var hojas := MultiMesh.new()
	hojas.transform_format = MultiMesh.TRANSFORM_3D
	hojas.use_colors = true
	hojas.mesh = crear_hoja()
	hojas.instance_count = int(zona.get_area() * densidad)
	for i in hojas.instance_count:
		var giro := Basis.from_euler(Vector3(azar.randf_range(-0.3, 0.3), azar.randf() * TAU, azar.randf_range(-0.3, 0.3)))
		var sitio := Vector3(azar.randf_range(zona.position.x, zona.end.x), 0.025, azar.randf_range(zona.position.y, zona.end.y))
		hojas.set_instance_transform(i, Transform3D(giro.scaled_local(Vector3.ONE * azar.randf_range(largo.x, largo.y)), sitio))
		hojas.set_instance_color(i, colores[azar.randi() % colores.size()] * azar.randf_range(0.8, 1.1))
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = hojas
	nodo.material_override = material
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)


## Hoja de 1 m de largo, doblada por el nervio.
static func crear_hoja() -> ArrayMesh:
	var malla := SurfaceTool.new()
	malla.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nervio: Array[Vector3] = [Vector3(0, 0, -0.5), Vector3(0, 0, 0.0), Vector3(0, 0.04, 0.5)]
	for lado: float in [-1.0, 1.0]:
		var ala := Vector3(lado * 0.32, 0.12, -0.05)
		for p: Vector3 in [nervio[0], ala, nervio[1], nervio[1], ala, nervio[2]]:
			malla.set_normal(Vector3.UP)
			malla.set_uv(Vector2(0.5, 0.2 if p.x == 0.0 else 1.0))
			malla.add_vertex(p)
	return malla.commit()
