class_name FilaDeVidas
extends Control
## Las vidas que quedan, en fila y con una imagen cada una. Las gastadas se ven apagadas.
## Si van por rondas, cada ronda se separa de las demás.

@export var imagen: Texture2D
@export_range(8.0, 100.0, 1.0, "suffix:px") var tamano := 38.0
@export_range(0.0, 100.0, 1.0, "suffix:px") var separacion := 4.0
@export_range(0.0, 100.0, 1.0, "suffix:px") var entre_rondas := 20.0
@export_range(0.0, 2.0, 0.05, "suffix:s") var fundido := 0.4
## Tiñe las gastadas.
@export var color_apagada := Color(0.28, 0.32, 0.45, 0.6)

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


## Con un total de cero no hay nada que enseñar. Sin decir cuántas van por ronda, van todas seguidas.
func poner(quedan: int, total: int, por_ronda := total) -> void:
	if _visible and quedan < _quedan:
		_golpe = 1.0
	_quedan = quedan
	_total = total
	_por_ronda = por_ronda
	_visible = total > 0
	queue_redraw()


func esconder() -> void:
	_visible = false


func _draw() -> void:
	if _total == 0:
		return
	var rondas := ceili(float(_total) / _por_ronda)
	var ancho := _total * tamano + (_total - rondas) * separacion + (rondas - 1) * entre_rondas
	var x := (size.x - ancho + tamano) / 2.0
	for i in _total:
		# Se gastan de derecha a izquierda.
		var lado := tamano * (1.0 + 0.6 * _golpe if i == _quedan else 1.0)
		var sitio := Rect2(Vector2(x, size.y / 2.0) - Vector2.ONE * lado / 2.0, Vector2.ONE * lado)
		draw_texture_rect(imagen, sitio, false, Color.WHITE if i < _quedan else color_apagada)
		x += tamano + (entre_rondas if (i + 1) % _por_ronda == 0 else separacion)
