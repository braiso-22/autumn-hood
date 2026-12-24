class_name Raton
extends Control
## Dibuja un ratón pequeño con uno de sus botones marcado.

const COLOR := Color.WHITE
const GROSOR := 2

var boton := MOUSE_BUTTON_LEFT:
	set(cual):
		boton = cual
		queue_redraw()


func _draw() -> void:
	var ancho := size.x
	var alto := size.y
	var redondo := int(ancho / 2.0)
	var de_los_botones := roundf(alto * 0.45)
	match boton:
		MOUSE_BUTTON_LEFT:
			_mancha(Rect2(0.0, 0.0, ancho / 2.0, de_los_botones), redondo, 0)
		MOUSE_BUTTON_RIGHT:
			_mancha(Rect2(ancho / 2.0, 0.0, ancho / 2.0, de_los_botones), 0, redondo)
		MOUSE_BUTTON_MIDDLE:
			_mancha(Rect2(ancho / 2.0 - 2.0, 3.0, 4.0, de_los_botones - 3.0), 2, 2)
		MOUSE_BUTTON_XBUTTON1:
			_mancha(Rect2(-3.0, de_los_botones + 2.0, 5.0, 5.0), 1, 1)
		MOUSE_BUTTON_XBUTTON2:
			_mancha(Rect2(-3.0, de_los_botones - 5.0, 5.0, 5.0), 1, 1)
	var borde := StyleBoxFlat.new()
	borde.draw_center = false
	borde.border_color = COLOR
	borde.set_border_width_all(GROSOR)
	borde.set_corner_radius_all(redondo)
	draw_style_box(borde, Rect2(Vector2.ZERO, size))
	draw_line(Vector2(GROSOR, de_los_botones), Vector2(ancho - GROSOR, de_los_botones), COLOR, 1.5)
	if boton != MOUSE_BUTTON_MIDDLE:
		draw_line(Vector2(ancho / 2.0, GROSOR), Vector2(ancho / 2.0, de_los_botones), COLOR, 1.5)


func _mancha(donde: Rect2, izquierda: int, derecha: int) -> void:
	var mancha := StyleBoxFlat.new()
	mancha.bg_color = COLOR
	mancha.corner_radius_top_left = izquierda
	mancha.corner_radius_top_right = derecha
	draw_style_box(mancha, donde)
