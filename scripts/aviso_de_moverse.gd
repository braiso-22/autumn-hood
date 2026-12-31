class_name AvisoDeMoverse
extends Control
## Enseña a moverse: si desde que se empieza pasa un rato sin que nadie haga nada, saca la cruceta WASD al lado del personaje, o un stick
## si se juega con mando.
## Se va para siempre en cuanto ya no hace falta.

@export var camara: Camera3D
@export var jugador: Jugador
## Lo que tarda en salir.
@export_range(0.0, 60.0, 0.5, "suffix:s") var espera := 6.0
## Desde los pies del personaje: cuánto sube y cuánto se aparta hacia la derecha de la pantalla.
@export_range(0.0, 3.0, 0.01, "suffix:m") var altura := 0.75
@export_range(0.0, 3.0, 0.01, "suffix:m") var separacion := 0.75
## Lo que tarda en aparecer o en irse.
@export_range(0.01, 2.0, 0.01, "suffix:s") var transicion := 0.2

var _tiempo := 0.0
var _abierto := 0.0
var _acabado := false

@onready var _cruceta: Control = %Cruceta
@onready var _stick: Control = %Stick


func _ready() -> void:
	Controles.cambiados.connect(_segun_con_que_se_juegue)
	_segun_con_que_se_juegue()
	hide()
	set_process(false)


## Desde aquí cuenta la espera.
func empezar() -> void:
	set_process(true)


func acabar() -> void:
	_acabado = true


func _process(delta: float) -> void:
	_tiempo += delta
	var sale := not _acabado and _tiempo >= espera
	_abierto = move_toward(_abierto, 1.0 if sale else 0.0, delta / transicion)
	if _acabado and is_zero_approx(_abierto):
		queue_free()
		return
	visible = _abierto > 0.0
	if not visible:
		return
	modulate.a = _abierto
	scale = Vector2.ONE * lerpf(0.4, 1.0, ease(_abierto, 0.4))
	position = camara.unproject_position(_sitio())


func _segun_con_que_se_juegue() -> void:
	_cruceta.visible = not Controles.con_mando()
	_stick.visible = Controles.con_mando()


func _sitio() -> Vector3:
	return jugador.global_position + Vector3.UP * altura + camara.global_basis.x * separacion
