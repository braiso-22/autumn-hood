class_name Prisma
## Mallas de hielo: un contorno con grosor y el canto matado. Las caras son planas, y el color del vértice va de 0, dentro, a 1, en el canto.

## Dónde empieza la escarcha del canto: 0 en el centro y 1 en el canto.
const ESCARCHA := 0.8


## Con la cara de arriba en y = 0. El contorno rodea al origen, en el sentido en que crece el ángulo.
static func malla(contorno: PackedVector2Array, grosor: float, canto: float, estrecha := 1.0) -> ArrayMesh:
	var hace := SurfaceTool.new()
	hace.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radio := 0.0
	for punto in contorno:
		radio += punto.length() / contorno.size()
	var dentro := (1.0 - canto / radio) * estrecha
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i + 1) % contorno.size()]
		var arriba_a := _en(a * dentro, 0.0)
		var arriba_b := _en(b * dentro, 0.0)
		_cara(hace, [Vector3.ZERO, arriba_a * ESCARCHA, arriba_b * ESCARCHA], [0.0, 0.0, 0.0])
		_cara(hace, [arriba_a * ESCARCHA, arriba_a, arriba_b], [0.0, 1.0, 1.0])
		_cara(hace, [arriba_a * ESCARCHA, arriba_b, arriba_b * ESCARCHA], [0.0, 1.0, 0.0])
		_lado(hace, arriba_a, arriba_b, _en(a * estrecha, -canto), _en(b * estrecha, -canto), 1.0, 1.0)
		_lado(hace, _en(a * estrecha, -canto), _en(b * estrecha, -canto), _en(a, -grosor), _en(b, -grosor), 1.0, 0.0)
	return hace.commit()


## Un polígono de tantos lados, con cada esquina un poco movida.
static func irregular(lados: int, radio: float, desorden: float, azar: RandomNumberGenerator) -> PackedVector2Array:
	var contorno := PackedVector2Array()
	for i in lados:
		var angulo := TAU * (i + azar.randf_range(-desorden, desorden)) / lados
		contorno.append(Vector2.from_angle(angulo) * radio * azar.randf_range(1.0 - desorden, 1.0 + desorden))
	return contorno


static func _en(punto: Vector2, altura: float) -> Vector3:
	return Vector3(punto.x, altura, punto.y)


static func _lado(hace: SurfaceTool, arriba_a: Vector3, arriba_b: Vector3, abajo_a: Vector3, abajo_b: Vector3, arriba: float, abajo: float) -> void:
	_cara(hace, [arriba_b, arriba_a, abajo_a], [arriba, arriba, abajo])
	_cara(hace, [arriba_b, abajo_a, abajo_b], [arriba, abajo, abajo])


static func _cara(hace: SurfaceTool, puntos: Array[Vector3], cuanto: Array[float]) -> void:
	var normal := (puntos[2] - puntos[0]).cross(puntos[1] - puntos[0]).normalized()
	for i in puntos.size():
		hace.set_normal(normal)
		hace.set_color(Color(cuanto[i], cuanto[i], cuanto[i]))
		hace.add_vertex(puntos[i])
