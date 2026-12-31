class_name MarcasDeVecinos
extends Control
## Una marca sobre cada vecino: una exclamación si todavía hace falta hablar con él para avanzar, y un bocadillo si solo es por charlar.
## Hablando o leyendo no sale ninguna.

@export var camara: Camera3D
@export var jugador: Jugador
@export var necesario: Texture2D
@export var opcional: Texture2D
@export_range(8.0, 128.0, 1.0, "suffix:px") var tamano := 44.0
## Desde dónde se ve cada una. La exclamación, desde más lejos, porque dice adónde ir.
@export_range(1.0, 100.0, 0.5, "suffix:m") var necesario_desde := 40.0
@export_range(1.0, 100.0, 0.5, "suffix:m") var opcional_desde := 14.0
## Lo que tardan en aparecer o en irse.
@export_range(0.01, 2.0, 0.01, "suffix:s") var transicion := 0.2
## La exclamación da saltitos.
@export_range(0.0, 20.0, 0.5, "suffix:px") var salto := 5.0
@export_range(0.1, 5.0, 0.05, "suffix:s") var cada_salto := 0.9

var _marcas: Dictionary[Vecino, TextureRect] = {}
var _se_ven := 0.0
var _tiempo := 0.0


func _ready() -> void:
	for vecino: Vecino in get_tree().get_nodes_in_group(Vecino.GRUPO):
		var marca := TextureRect.new()
		marca.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marca.size = Vector2.ONE * tamano
		add_child(marca)
		_marcas[vecino] = marca


func _process(delta: float) -> void:
	_tiempo += delta
	_se_ven = move_toward(_se_ven, 0.0 if jugador.ocupado() else 1.0, delta / transicion)
	for vecino in _marcas:
		_poner(_marcas[vecino], vecino)


func _poner(marca: TextureRect, vecino: Vecino) -> void:
	var punto := vecino.punto_de_la_marca()
	marca.visible = _se_ven > 0.0 and not camara.is_position_behind(punto)
	if not marca.visible:
		return
	var hace_falta := vecino.ficha.hace_falta_para_avanzar(jugador.memoria)
	var desde := necesario_desde if hace_falta else opcional_desde
	marca.texture = necesario if hace_falta else opcional
	# Aparece poco a poco en el último cuarto de la distancia.
	marca.modulate.a = _se_ven * smoothstep(desde, desde * 0.75, vecino.global_position.distance_to(jugador.global_position))
	var sube := absf(sin(_tiempo * PI / cada_salto)) * salto if hace_falta else 0.0
	marca.position = camara.unproject_position(punto) - marca.size / 2.0 + Vector2.UP * sube
