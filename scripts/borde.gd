class_name Borde
extends Path3D
## Muro invisible que rodea la zona por la que se puede caminar.
## Sigue la curva: para cambiar la forma del claro basta con mover sus puntos en el editor.
## Es macizo y crece hacia fuera: una lámina la atravesaría lo que alguien apretase contra ella.

## Todo lo que cierra un escenario, también lo que no es un nodo de estos: las paredes de la casa por dentro, por ejemplo.
const GRUPO := &"borde"

@export_range(0.5, 20.0, 0.5, "suffix:m") var alto := 4.0
@export_range(0.5, 5.0, 0.5, "suffix:m") var grosor := 1.0
## Separación entre los puntos del muro: más corta, más suave.
@export_range(0.1, 5.0, 0.1, "suffix:m") var tramo := 0.5


func _ready() -> void:
	var cuerpo := StaticBody3D.new()
	var puntos := curve.tessellate_even_length(6, tramo)
	var hacia_fuera := _lado_de_fuera(puntos)
	for i in puntos.size() - 1:
		var choque := CollisionShape3D.new()
		choque.shape = _bloque(puntos[i], puntos[i + 1], hacia_fuera)
		cuerpo.add_child(choque)
	cuerpo.add_to_group(GRUPO)
	add_child(cuerpo)


## Un trozo recto de muro, con la cara de dentro justo en la curva. Se ensancha hacia fuera para que los costados también
## empujen hacia dentro: si fueran rectos, algo hundido entre dos trozos se quedaría encajado.
func _bloque(a: Vector3, b: Vector3, hacia_fuera: float) -> ConvexPolygonShape3D:
	var avance := (b - a).normalized()
	var fuera := avance.cross(Vector3.UP) * hacia_fuera * grosor
	var ensanche := avance * grosor * 0.5
	var planta: Array[Vector3] = [a, b, b + fuera + ensanche, a + fuera - ensanche]
	var puntos := PackedVector3Array()
	for p in planta:
		puntos.append_array([p, p + Vector3.UP * alto])
	var bloque := ConvexPolygonShape3D.new()
	bloque.points = puntos
	return bloque


## 1 o -1 según el sentido en que esté dibujada la curva.
func _lado_de_fuera(puntos: PackedVector3Array) -> float:
	var contorno := PackedVector2Array()
	for p in puntos:
		contorno.append(Vector2(p.x, p.z))
	return 1.0 if Geometry2D.is_polygon_clockwise(contorno) else -1.0
