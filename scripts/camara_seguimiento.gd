class_name CamaraSeguimiento
extends Camera3D
## Acompaña al jugador sin girar a su alrededor: se mueve y se para exactamente a la vez que él.
## La vista de juego es la que tenga la cámara respecto a él en la escena. Con la rueda o el trackpad se acerca a su cabeza.

@export var objetivo: Jugador
@export var ajustes: AjustesCamara

## La vista de juego: a qué distancia queda la cabeza, cuánto se aparta del centro de la pantalla y con qué giro se mira.
var _distancia: float
## Por cada metro de distancia, para que valga igual de lejos que de cerca.
var _descentrado: Vector3
var _orientacion: Quaternion
var _orientacion_de_cerca: Quaternion

@onready var _zoom := Zoom.new(ajustes)


func _ready() -> void:
	var desde_la_cabeza := global_position - objetivo.global_position - Vector3.UP * ajustes.cerca_altura
	_orientacion = global_basis.get_rotation_quaternion()
	_distancia = desde_la_cabeza.dot(global_basis.z)
	_descentrado = desde_la_cabeza * global_basis / _distancia - Vector3.BACK
	_orientacion_de_cerca = Quaternion.from_euler(Vector3(-ajustes.cerca_inclinacion, global_rotation.y, 0.0))
	# Después del jugador, para usar su posición de este mismo paso.
	process_physics_priority = 1


func _unhandled_input(evento: InputEvent) -> void:
	var cantidad := _lo_que_acerca(evento)
	if is_zero_approx(cantidad):
		return
	get_viewport().set_input_as_handled()
	_zoom.acercar(cantidad)


func _physics_process(delta: float) -> void:
	_zoom.avanzar(delta, objetivo.parado())
	var cuanto := _zoom.cuanto()
	# En proporción y no en metros, para que cada muesca de la rueda acerque lo mismo a la vista.
	var distancia := _distancia * pow(ajustes.cerca_distancia / _distancia, cuanto)
	var giro := Basis(_orientacion.slerp(_orientacion_de_cerca, cuanto))
	var desde_la_cabeza := giro * (Vector3.BACK + _descentrado * (1.0 - cuanto)) * distancia
	global_transform = Transform3D(giro, objetivo.global_position + Vector3.UP * ajustes.cerca_altura + desde_la_cabeza)


## Parte del recorrido del zoom que pide un gesto; en negativo, aleja. Cero si no es un gesto de zoom.
func _lo_que_acerca(evento: InputEvent) -> float:
	if evento is InputEventMouseButton and evento.is_pressed():
		var boton: InputEventMouseButton = evento
		match boton.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				return ajustes.por_muesca
			MOUSE_BUTTON_WHEEL_DOWN:
				return -ajustes.por_muesca
	elif evento is InputEventMagnifyGesture:
		var pellizco: InputEventMagnifyGesture = evento
		return (pellizco.factor - 1.0) * ajustes.por_pellizco
	elif evento is InputEventPanGesture:
		# Hacia abajo es positivo, igual que la rueda hacia abajo.
		var deslizar: InputEventPanGesture = evento
		return -deslizar.delta.y * ajustes.por_deslizar
	return 0.0
