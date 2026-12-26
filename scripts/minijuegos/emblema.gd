class_name Emblema
extends Control
## Dibuja un distintivo: la forma rellena de su color, con un borde oscuro para que se vea sobre cualquier fondo.

const BORDE := Color(0.08, 0.06, 0.12, 0.95)

@export var distintivo: Distintivo:
	set(cual):
		distintivo = cual
		queue_redraw()


func _draw() -> void:
	if distintivo:
		dibujar(self, size / 2.0, minf(size.x, size.y) / 2.0 - 3.0, distintivo)


static func dibujar(en: CanvasItem, centro: Vector2, radio: float, cual: Distintivo) -> void:
	var puntos := cual.contorno(radio)
	for i in puntos.size():
		puntos[i] += centro
	var cerrado := puntos.duplicate()
	cerrado.append_array([puntos[0], puntos[1]])
	en.draw_polyline(cerrado, BORDE, maxf(radio * 0.5, 4.0), true)
	en.draw_colored_polygon(puntos, cual.color)
	en.draw_polyline(cerrado, cual.color, 1.0, true)
