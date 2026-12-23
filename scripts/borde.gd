class_name Borde
extends Path3D
## Muro invisible que rodea la zona por la que se puede caminar.
## Sigue la curva: para cambiar la forma del claro basta con mover sus puntos en el editor.

@export_range(0.5, 20.0, 0.5, "suffix:m") var alto := 4.0
## Separación entre los puntos del muro: más corta, más suave.
@export_range(0.1, 5.0, 0.1, "suffix:m") var tramo := 0.5


func _ready() -> void:
	var muro := ConcavePolygonShape3D.new()
	muro.backface_collision = true
	muro.set_faces(_caras(curve.tessellate_even_length(6, tramo)))
	var choque := CollisionShape3D.new()
	choque.shape = muro
	var cuerpo := StaticBody3D.new()
	cuerpo.add_child(choque)
	add_child(cuerpo)


func _caras(puntos: PackedVector3Array) -> PackedVector3Array:
	var arriba := Vector3.UP * alto
	var caras := PackedVector3Array()
	for i in puntos.size() - 1:
		var a := puntos[i]
		var b := puntos[i + 1]
		caras.append_array([a, b, b + arriba, a, b + arriba, a + arriba])
	return caras
