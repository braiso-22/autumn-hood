class_name BotonDeMando
extends Control
## Dibuja un botón del mando por el sitio que ocupa, sin letras, para que valga con cualquiera: el rombo o los de atrás con el suyo relleno,
## o un stick inclinado hacia donde toca. El derecho lleva al lado el izquierdo, pequeño. Sin ninguno puesto, un stick con las cuatro direcciones.

const COLOR := Color.WHITE
const GROSOR := 1.5
## Dónde queda cada uno en el rombo.
const DEL_ROMBO: Dictionary[JoyButton, Vector2] = {
	JOY_BUTTON_A: Vector2.DOWN, JOY_BUTTON_B: Vector2.RIGHT, JOY_BUTTON_X: Vector2.LEFT, JOY_BUTTON_Y: Vector2.UP,
}
const DEL_STICK_DERECHO: Array[JoyAxis] = [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]

var boton: InputEvent:
	set(cual):
		boton = cual
		queue_redraw()


func _draw() -> void:
	var pulsado := boton as InputEventJoypadButton
	var movido := boton as InputEventJoypadMotion
	if pulsado and pulsado.button_index in DEL_ROMBO:
		_rombo(pulsado.button_index)
	elif pulsado:
		_de_atras(pulsado.button_index == JOY_BUTTON_RIGHT_SHOULDER, false)
	elif movido and movido.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		_de_atras(movido.axis == JOY_AXIS_TRIGGER_RIGHT, true)
	elif movido:
		_inclinado(movido)
	else:
		_stick_con_flechas()


func _rombo(cual: JoyButton) -> void:
	var radio := size.x * 0.17
	for otro: JoyButton in DEL_ROMBO:
		var centro := size / 2.0 + DEL_ROMBO[otro] * (size.x / 2.0 - radio)
		if otro == cual:
			draw_circle(centro, radio + GROSOR / 2.0, COLOR, true, -1.0, true)
		else:
			draw_circle(centro, radio - GROSOR / 2.0, COLOR, false, GROSOR, true)


## El mando de frente: arriba los gatillos, más altos, y debajo los botones.
func _de_atras(a_la_derecha: bool, gatillo: bool) -> void:
	var ancho := size.x * 0.44
	for derecha: bool in [false, true]:
		var x := size.x - ancho if derecha else 0.0
		var suyo := derecha == a_la_derecha
		_caja(Rect2(x, 0.0, ancho, size.y * 0.44), 5, suyo and gatillo)
		_caja(Rect2(x, size.y * 0.56, ancho, size.y * 0.27), 2, suyo and not gatillo)


func _inclinado(hacia: InputEventJoypadMotion) -> void:
	var direccion := Vector2(hacia.axis_value, 0.0) if hacia.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_RIGHT_X] else Vector2(0.0, hacia.axis_value)
	if hacia.axis in DEL_STICK_DERECHO:
		var pequeno := size.x * 0.12
		draw_circle(Vector2(pequeno + 0.5, size.y * 0.3), pequeno, COLOR, false, 1.0, true)
		var radio := size.x * 0.34
		_stick(Vector2(size.x - radio - GROSOR / 2.0, size.y / 2.0), radio, direccion)
	else:
		_stick(size / 2.0, size.x / 2.0 - GROSOR, direccion)


## Con las flechas alrededor, el stick queda más pequeño.
func _stick_con_flechas() -> void:
	var fuera := size.x / 2.0 - GROSOR
	for lado: Vector2 in DEL_ROMBO.values():
		_flecha(size / 2.0 + lado * fuera, lado, fuera * 0.24)
	_stick(size / 2.0, fuera * 0.62, Vector2.ZERO)


func _stick(centro: Vector2, radio: float, hacia: Vector2) -> void:
	draw_circle(centro, radio, COLOR, false, GROSOR, true)
	draw_circle(centro + hacia * radio * 0.45, radio * 0.5, COLOR, true, -1.0, true)


func _flecha(punta: Vector2, hacia: Vector2, tamano: float) -> void:
	var base := punta - hacia * tamano
	draw_colored_polygon(PackedVector2Array([punta, base + hacia.orthogonal() * tamano, base - hacia.orthogonal() * tamano]), COLOR)


## Redonda por arriba y casi recta por abajo.
func _caja(donde: Rect2, redondo: int, rellena: bool) -> void:
	var caja := StyleBoxFlat.new()
	caja.draw_center = rellena
	caja.bg_color = COLOR
	caja.border_color = COLOR
	caja.set_border_width_all(1)
	caja.set_corner_radius_all(1)
	caja.corner_radius_top_left = redondo
	caja.corner_radius_top_right = redondo
	draw_style_box(caja, donde)
