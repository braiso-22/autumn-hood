@tool
class_name Orilla
extends MeshInstance3D
## El suelo nevado alrededor de un lago: una llanura con un agujero de borde irregular, que baja hasta el agua.

const LADOS := 140

## El agujero: media anchura y medio fondo.
@export var lago := Vector2(10.4, 7.4)
@export_range(0.0, 3.0, 0.05, "suffix:m") var desorden := 0.55
@export var pendiente := Vector2(1.1, 0.75)
@export_range(1.0, 200.0, 1.0, "suffix:m") var hasta := 80.0
@export var semilla := 3


func _ready() -> void:
	var olas := FastNoiseLite.new()
	olas.seed = semilla
	olas.frequency = 0.5
	var hace := SurfaceTool.new()
	hace.begin(Mesh.PRIMITIVE_TRIANGLES)
	hace.set_smooth_group(0)
	# De dentro hacia fuera: debajo del agua, lo alto de la orilla, un poco más allá y el fondo.
	var anillos: Array[Vector2] = [Vector2(0.0, -pendiente.y), Vector2(pendiente.x * 0.55, 0.02), Vector2(pendiente.x, 0.14), Vector2(pendiente.x * 2.6, 0.0), Vector2(hasta, 0.0)]
	for i in LADOS:
		for j in anillos.size() - 1:
			var a := _punto(i, anillos[j], olas)
			var b := _punto(i + 1, anillos[j], olas)
			var c := _punto(i, anillos[j + 1], olas)
			var d := _punto(i + 1, anillos[j + 1], olas)
			for punto: Vector3 in [a, c, d, a, d, b]:
				hace.add_vertex(punto)
	hace.index()
	hace.generate_normals()
	mesh = hace.commit()


## Lo que se aleja del agua y a qué altura.
func _punto(lado: int, anillo: Vector2, olas: FastNoiseLite) -> Vector3:
	var rumbo := Vector2.from_angle(TAU * (lado % LADOS) / LADOS)
	var borde := rumbo * lago + rumbo * olas.get_noise_2d(rumbo.x * 6.0, rumbo.y * 6.0) * desorden * 2.0
	var punto := borde + rumbo * anillo.x
	return Vector3(punto.x, anillo.y, punto.y)
