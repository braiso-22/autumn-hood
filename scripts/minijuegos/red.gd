@tool
class_name Red
extends MeshInstance3D
## La red de una portería: una cuadrícula de hilos por detrás, por los lados y por arriba. Solo se ve; quien para el balón es el borde del campo.

const COLOR := Color(0.95, 0.94, 0.88, 0.5)

@export_range(0.1, 10.0, 0.05, "suffix:m") var fondo := 1.2
@export_range(0.1, 20.0, 0.05, "suffix:m") var ancho := 3.5
@export_range(0.1, 10.0, 0.05, "suffix:m") var alto := 1.65
## Lo que se mete por arriba respecto al suelo, para que caiga en cuesta.
@export_range(0.0, 1.0, 0.05) var caida := 0.45
@export_range(0.02, 1.0, 0.01, "suffix:m") var cuadro := 0.18


func _ready() -> void:
	var hilos := PackedVector3Array()
	var arriba := fondo * caida
	var medio := ancho / 2.0
	_pano(hilos, Vector3(fondo, 0.0, -medio), Vector3(fondo, 0.0, medio), Vector3(arriba, alto, -medio), Vector3(arriba, alto, medio))
	_pano(hilos, Vector3(0.0, alto, -medio), Vector3(0.0, alto, medio), Vector3(arriba, alto, -medio), Vector3(arriba, alto, medio))
	for lado: float in [-medio, medio]:
		_pano(hilos, Vector3(0.0, 0.0, lado), Vector3(fondo, 0.0, lado), Vector3(0.0, alto, lado), Vector3(arriba, alto, lado))
	var partes := []
	partes.resize(Mesh.ARRAY_MAX)
	partes[Mesh.ARRAY_VERTEX] = hilos
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, partes)
	var pintura := StandardMaterial3D.new()
	pintura.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pintura.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pintura.albedo_color = COLOR
	malla.surface_set_material(0, pintura)
	mesh = malla


## Los hilos de un trozo de cuatro esquinas: dos de abajo y las dos de encima.
func _pano(hilos: PackedVector3Array, a: Vector3, b: Vector3, a_arriba: Vector3, b_arriba: Vector3) -> void:
	var a_lo_ancho := maxi(roundi(a.distance_to(b) / cuadro), 1)
	for i in a_lo_ancho + 1:
		var u := float(i) / a_lo_ancho
		hilos.append_array([a.lerp(b, u), a_arriba.lerp(b_arriba, u)])
	var a_lo_alto := maxi(roundi(a.distance_to(a_arriba) / cuadro), 1)
	for i in a_lo_alto + 1:
		var u := float(i) / a_lo_alto
		hilos.append_array([a.lerp(a_arriba, u), b.lerp(b_arriba, u)])
