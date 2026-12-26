class_name Distintivo
extends Resource
## Lo que diferencia a un equipo, o a cada uno si van todos contra todos: un color y una forma, siempre juntos, para quien no distinga los colores.

enum Forma { CIRCULO, CUADRADO, TRIANGULO, ROMBO, ESTRELLA, CRUZ }

const PUNTOS_DEL_CIRCULO := 32
## Lo que mide cada una respecto al radio, para que todas parezcan igual de grandes.
const TAMANO: Dictionary[Forma, float] = {
	Forma.CIRCULO: 0.92, Forma.CUADRADO: 1.14, Forma.TRIANGULO: 1.18, Forma.ROMBO: 1.16, Forma.ESTRELLA: 1.24, Forma.CRUZ: 1.1,
}

## El del color, en masculino: «azul».
@export var nombre := ""
@export var color := Color.WHITE
@export var forma := Forma.CIRCULO


## Los puntos de su borde alrededor del centro, con la Y hacia abajo, como en la pantalla.
func contorno(radio: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	match forma:
		Forma.CIRCULO:
			puntos = _estrellado(PUNTOS_DEL_CIRCULO, 1.0)
		Forma.CUADRADO:
			puntos = _estrellado(4, 1.0, PI / 4.0)
		Forma.TRIANGULO:
			puntos = _estrellado(3, 1.0)
		Forma.ROMBO:
			puntos = [Vector2(0.0, -1.0), Vector2(0.72, 0.0), Vector2(0.0, 1.0), Vector2(-0.72, 0.0)]
		Forma.ESTRELLA:
			puntos = _estrellado(5, 0.48)
		Forma.CRUZ:
			for giro in 4:
				for esquina: Vector2 in [Vector2(-0.34, -0.34), Vector2(-0.34, -0.94), Vector2(0.34, -0.94)]:
					puntos.append(esquina.rotated(giro * PI / 2.0))
	for i in puntos.size():
		puntos[i] *= radio * TAMANO[forma]
	return puntos


## Rellena y de pie, mirando hacia +Z.
func malla(radio: float) -> ArrayMesh:
	var borde := contorno(radio)
	var vertices := PackedVector3Array()
	for i in Geometry2D.triangulate_polygon(borde):
		vertices.append(Vector3(borde[i].x, -borde[i].y, 0.0))
	return _hacer_malla(vertices)


## Solo el borde, y tumbada en el suelo.
func aro(radio: float, grosor: float) -> ArrayMesh:
	var fuera := contorno(radio)
	var dentro := contorno(radio - grosor)
	var vertices := PackedVector3Array()
	for i in fuera.size():
		var otro := (i + 1) % fuera.size()
		for punto: Vector2 in [fuera[i], fuera[otro], dentro[i], dentro[i], fuera[otro], dentro[otro]]:
			vertices.append(Vector3(punto.x, 0.0, punto.y))
	return _hacer_malla(vertices)


## Con el color tal cual, sin que lo cambie la luz.
func pintura(opacidad := 1.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color(color, opacidad)
	if opacidad < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material


## Puntas repartidas por igual desde arriba. Con el valle a menos de 1, entre punta y punta se mete hacia dentro.
func _estrellado(puntas: int, valle: float, giro := 0.0) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in puntas:
		puntos.append(Vector2.UP.rotated(giro + TAU * i / puntas))
		if valle < 1.0:
			puntos.append(Vector2.UP.rotated(giro + TAU * (i + 0.5) / puntas) * valle)
	return puntos


func _hacer_malla(vertices: PackedVector3Array) -> ArrayMesh:
	var partes := []
	partes.resize(Mesh.ARRAY_MAX)
	partes[Mesh.ARRAY_VERTEX] = vertices
	var nueva := ArrayMesh.new()
	nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
	return nueva
