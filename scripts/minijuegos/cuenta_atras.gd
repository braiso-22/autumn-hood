class_name CuentaAtras
extends Node
## Hace que una bomba explote sola un rato después de caer, la pateen o no. Al final avisa: parpadea en rojo cada vez más deprisa, y un aro en
## el suelo marca hasta dónde empuja.

signal estalla(sitio: Vector3, radio: float)

## Por encima de la hierba, para que no lo tape.
const ALTURA_DEL_ARO := 0.12

@export var bomba: Proyectil
@export var bola: MeshInstance3D
## De un metro de radio.
@export var aro: MeshInstance3D
## Desde que toca el suelo.
@export_range(0.5, 60.0, 0.5, "suffix:s") var dura := 8.0
## Lo que avisa antes de explotar.
@export_range(0.0, 10.0, 0.1, "suffix:s") var avisa := 2.0
## Hasta dónde empuja.
@export_range(0.5, 10.0, 0.1, "suffix:m") var radio := 2.4
## Parpadeos por segundo al empezar a avisar y justo antes de explotar.
@export var parpadeo := Vector2(2.0, 8.0)
## Lo que se le pone por encima a la bola. Uno por bomba.
@export var brillo: StandardMaterial3D

var _queda := 0.0
var _fase := 0.0


func _ready() -> void:
	_queda = dura
	aro.top_level = true
	aro.scale = Vector3(radio, 1.0, radio)
	aro.hide()


func a_punto() -> bool:
	return _queda < avisa and bomba.en_el_suelo()


func _physics_process(delta: float) -> void:
	if not bomba.en_el_suelo():
		return
	_queda -= delta
	if _queda <= 0.0:
		bomba.romper()
		estalla.emit(bomba.global_position, radio)


func _process(delta: float) -> void:
	aro.visible = a_punto()
	if not aro.visible:
		return
	var cuanto := 1.0 - _queda / avisa
	_fase += delta * lerpf(parpadeo.x, parpadeo.y, cuanto)
	brillo.albedo_color.a = 0.5 - 0.5 * cos(_fase * TAU)
	bola.material_overlay = brillo
	var sitio := bomba.get_global_transform_interpolated().origin
	aro.global_position = Vector3(sitio.x, ALTURA_DEL_ARO, sitio.z)
