class_name VidasDelGigante
extends Control
## Los bellotazos que le quedan al gigante, dibujados como castañas arriba de la pantalla y separados por rondas.
## Las que ya ha recibido se quedan apagadas.

@export_range(8.0, 100.0, 1.0, "suffix:px") var tamano := 30.0
@export_range(0.0, 100.0, 1.0, "suffix:px") var separacion := 8.0
@export_range(0.0, 100.0, 1.0, "suffix:px") var entre_rondas := 24.0
@export_range(0.0, 2.0, 0.05, "suffix:s") var fundido := 0.4
@export var color_castana := Color("8f3f1c")
@export var color_brillo := Color("d98a55")
## La mancha clara de abajo.
@export var color_base := Color("e8c48f")
@export var color_apagada := Color("6f7a9c73")
@export var color_borde := Color("0b0d1c")

var _quedan := 0
var _total := 0
var _por_ronda := 1
## Lo que crece la última que se ha apagado, de 1 a 0.
var _golpe := 0.0
var _visible := false


func _ready() -> void:
	modulate.a = 0.0


func _process(delta: float) -> void:
	modulate.a = move_toward(modulate.a, 1.0 if _visible else 0.0, delta / fundido)
	if _golpe > 0.0:
		_golpe = maxf(_golpe - delta * 3.0, 0.0)
		queue_redraw()


func poner(quedan: int, total: int, por_ronda: int) -> void:
	if _visible and quedan < _quedan:
		_golpe = 1.0
	_quedan = quedan
	_total = total
	_por_ronda = por_ronda
	_visible = true
	queue_redraw()


func esconder() -> void:
	_visible = false


func _draw() -> void:
	var rondas := ceili(float(_total) / _por_ronda)
	var ancho := _total * tamano + (_total - rondas) * separacion + (rondas - 1) * entre_rondas
	var x := (size.x - ancho + tamano) / 2.0
	for i in _total:
		# Se gastan de derecha a izquierda.
		var crece := 1.0 + 0.6 * _golpe if i == _quedan else 1.0
		_dibujar_castana(Vector2(x, size.y / 2.0), tamano * crece, i < _quedan)
		x += tamano + (entre_rondas if (i + 1) % _por_ronda == 0 else separacion)


func _dibujar_castana(centro: Vector2, alto: float, entera: bool) -> void:
	if not entera:
		draw_colored_polygon(_silueta(centro, alto, 0.0), color_apagada)
		return
	draw_colored_polygon(_silueta(centro, alto, alto * 0.09), color_borde)
	draw_colored_polygon(_silueta(centro, alto, 0.0), color_castana)
	draw_colored_polygon(_mancha(centro, alto), color_base)
	draw_polyline(_reflejo(centro, alto), color_brillo, alto * 0.08, true)


## Ancha y panzuda, casi plana por abajo y acabada en una puntita por arriba.
func _silueta(centro: Vector2, alto: float, borde: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in 48:
		var angulo := TAU * i / 48.0
		var hacia := Vector2(sin(angulo), -cos(angulo))
		var punta := 0.2 * exp(-(wrapf(angulo, -PI, PI) / 0.22) ** 2)
		var sitio := Vector2(hacia.x * 0.52, hacia.y * (0.4 if hacia.y < 0.0 else 0.36) - punta)
		puntos.append(centro + sitio * alto + hacia * borde)
	return puntos


func _mancha(centro: Vector2, alto: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in 13:
		var angulo := lerpf(0.68, 1.32, i / 12.0) * PI
		puntos.append(centro + Vector2(sin(angulo) * 0.52, -cos(angulo) * 0.36) * alto)
	for i in range(1, 8):
		var x := lerpf(-0.44, 0.44, i / 8.0)
		puntos.append(centro + Vector2(x, 0.19 - 0.06 * (1.0 - (x / 0.44) ** 2)) * alto)
	return puntos


func _reflejo(centro: Vector2, alto: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in 9:
		var angulo := lerpf(-1.25, -0.55, i / 8.0)
		puntos.append(centro + Vector2(sin(angulo) * 0.37, -cos(angulo) * 0.27) * alto)
	return puntos
