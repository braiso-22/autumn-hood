class_name FlechaDePatada
extends MeshInstance3D
## Una punta en el suelo, pegada por fuera al aro del personaje, que dice hacia dónde va a salir la patada. Se ve mientras se mantiene la tecla
## de correr, quieto o en marcha.

@export var jugador: Jugador
## Donde empieza y donde acaba, desde el personaje. Empieza donde ya no llega el aro, tenga la forma que tenga.
@export_range(0.0, 5.0, 0.01, "suffix:m") var base := 0.84
@export_range(0.0, 5.0, 0.01, "suffix:m") var punta := 1.6
@export_range(0.0, 5.0, 0.01, "suffix:m") var ancho := 0.66
## Lo que se mete por detrás hacia la punta.
@export_range(0.0, 1.0, 0.01, "suffix:m") var muesca := 0.2
@export_range(0.0, 0.2, 0.005, "suffix:m") var borde := 0.045
## Lo que tarda en salir y en esconderse. Así no parpadea si la tecla solo se toca un instante.
@export_range(0.01, 1.0, 0.01, "suffix:s") var tarda := 0.12

var _cuanto := 0.0


func _ready() -> void:
	mesh = _malla()


func _physics_process(delta: float) -> void:
	_cuanto = move_toward(_cuanto, 1.0 if jugador.apuntando() else 0.0, delta / tarda)
	var se_veia := visible
	visible = _cuanto > 0.0
	if not visible:
		return
	# Al esconderse se queda como estaba, aunque el personaje ya se esté girando.
	if jugador.apuntando():
		var rumbo := jugador.rumbo_de_la_patada()
		rotation.y = atan2(rumbo.x, rumbo.z)
	scale = Vector3.ONE * _cuanto
	if not se_veia:
		reset_physics_interpolation()


## Se ve también a través del personaje y del balón: si no, la taparían justo al ir a patearlo o al apuntar hacia el fondo.
func pintar(distintivo: Distintivo) -> void:
	var pintura := distintivo.pintura(0.95)
	pintura.no_depth_test = true
	pintura.vertex_color_use_as_albedo = true
	material_override = pintura


## Tumbada, apuntando a donde mira el nodo. El borde va primero, para que lo de dentro lo tape.
func _malla() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var colores := PackedColorArray()
	var medio := ancho / 2.0
	var fuera: Array[Vector2] = [Vector2(0.0, punta), Vector2(medio, base), Vector2(0.0, base + muesca), Vector2(-medio, base)]
	var dentro := Geometry2D.offset_polygon(PackedVector2Array(fuera), -borde, Geometry2D.JOIN_MITER)[0]
	for parte: Array in [[PackedVector2Array(fuera), Color.BLACK], [dentro, Color.WHITE]]:
		var puntos: PackedVector2Array = parte[0]
		for cual in Geometry2D.triangulate_polygon(puntos):
			vertices.append(Vector3(puntos[cual].x, 0.0, puntos[cual].y))
			colores.append(parte[1])
	var partes := []
	partes.resize(Mesh.ARRAY_MAX)
	partes[Mesh.ARRAY_VERTEX] = vertices
	partes[Mesh.ARRAY_COLOR] = colores
	var nueva := ArrayMesh.new()
	nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
	return nueva
