class_name BotonDeMando
extends Control
## Dibuja un botón del mando por el sitio que ocupa, sin letras, para que valga con cualquiera: el rombo o los de atrás con el suyo relleno,
## o un stick inclinado hacia donde toca. Sin ninguno puesto, un stick con las cuatro direcciones.

const COLOR := Color.WHITE
const GROSOR := 1.5
## Dónde queda cada uno en el rombo.
const DEL_ROMBO: Dictionary[JoyButton, Vector2] = {
	JOY_BUTTON_A: Vector2.DOWN, JOY_BUTTON_B: Vector2.RIGHT, JOY_BUTTON_X: Vector2.LEFT, JOY_BUTTON_Y: Vector2.UP,
}
const DE_ATRAS: Array[JoyButton] = [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]

var boton: InputEvent:
	set(cual):
		boton = cual
		queue_redraw()


func _draw() -> void:
	var pulsado := boton as InputEventJoypadButton
	if pulsado and pulsado.button_index in DEL_ROMBO:
		_rombo(pulsado.button_index)
	elif pulsado and pulsado.button_index in DE_ATRAS:
		_de_atras(pulsado.button_index)
	else:
		_stick(boton as InputEventJoypadMotion)


func _rombo(cual: JoyButton) -> void:
	var radio := size.x * 0.17
	for otro: JoyButton in DEL_ROMBO:
		var centro := size / 2.0 + DEL_ROMBO[otro] * (size.x / 2.0 - radio)
		if otro == cual:
			draw_circle(centro, radio + GROSOR / 2.0, COLOR, true, -1.0, true)
		else:
			draw_circle(centro, radio - GROSOR / 2.0, COLOR, false, GROSOR, true)


## El mando de frente, con los dos botones asomando por arriba.
func _de_atras(cual: JoyButton) -> void:
	var ancho := size.x
	var alto := size.y
	var pestana := Vector2(ancho * 0.4, alto * 0.3)
	_caja(Rect2(Vector2(0.0, alto * 0.08), pestana), 3, cual == JOY_BUTTON_LEFT_SHOULDER)
	_caja(Rect2(Vector2(ancho - pestana.x, alto * 0.08), pestana), 3, cual == JOY_BUTTON_RIGHT_SHOULDER)
	_caja(Rect2(0.0, alto * 0.46, ancho, alto * 0.46), 5, false)


func _stick(hacia: InputEventJoypadMotion) -> void:
	var centro := size / 2.0
	var fuera := size.x / 2.0 - GROSOR
	var direccion := Vector2.ZERO
	if hacia:
		direccion = Vector2(hacia.axis_value, 0.0) if hacia.axis == JOY_AXIS_LEFT_X else Vector2(0.0, hacia.axis_value)
	else:
		# Con las flechas alrededor, el stick queda más pequeño.
		for lado: Vector2 in DEL_ROMBO.values():
			_flecha(centro + lado * fuera, lado, fuera * 0.24)
		fuera *= 0.62
	draw_circle(centro, fuera, COLOR, false, GROSOR, true)
	draw_circle(centro + direccion * fuera * 0.45, fuera * 0.5, COLOR, true, -1.0, true)


func _flecha(punta: Vector2, hacia: Vector2, tamano: float) -> void:
	var base := punta - hacia * tamano
	draw_colored_polygon(PackedVector2Array([punta, base + hacia.orthogonal() * tamano, base - hacia.orthogonal() * tamano]), COLOR)


func _caja(donde: Rect2, redondo: int, rellena: bool) -> void:
	var caja := StyleBoxFlat.new()
	caja.draw_center = rellena
	caja.bg_color = COLOR
	caja.border_color = COLOR
	caja.set_border_width_all(2)
	caja.set_corner_radius_all(redondo)
	draw_style_box(caja, donde)
