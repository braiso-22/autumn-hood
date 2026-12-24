class_name CamaraSeguimiento
extends Camera3D
## Acompaña al jugador sin girar a su alrededor: se mueve y se para exactamente a la vez que él.
## La vista de juego es la que tenga la cámara respecto a él en la escena. Con la rueda, el trackpad o sus teclas se acerca a su cabeza.

@export var objetivo: Jugador
@export var ajustes: AjustesCamara

## La vista de juego: a qué distancia queda la cabeza, cuánto se aparta del centro de la pantalla y con qué giro se mira.
var _distancia: float
## Por cada metro de distancia, para que valga igual de lejos que de cerca.
var _descentrado: Vector3
var _orientacion: Quaternion
var _orientacion_de_cerca: Quaternion
## De 1, recién golpeado, a 0, quieta.
var _temblor := 0.0
var _fuerza_del_temblor := 0.0
## Metros por debajo de la cabeza a los que mira, para cuando no está de pie.
var _bajada := 0.0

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
	_zoom.acercar(_lo_que_acerca(evento))


## Se planta con el zoom que se le diga, de 0 a 1, allí donde esté el jugador, mirando esos metros por debajo de su cabeza.
func encuadrar(cuanto: float, bajada := 0.0) -> void:
	_zoom.poner(cuanto)
	_bajada = bajada
	_colocarse(Vector3.ZERO)
	reset_physics_interpolation()


## Vuelve despacio a la vista de juego.
func alejarse(segundos: float) -> void:
	var paso := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	paso.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	paso.tween_method(_zoom.poner, _zoom.cuanto(), 0.0, segundos)
	paso.parallel().tween_property(self, ^"_bajada", 0.0, segundos)


## La fuerza va de 0 a 1. Un golpe flojo casi no se nota.
func temblar(fuerza: float) -> void:
	_temblor = 1.0
	_fuerza_del_temblor = fuerza * fuerza


func _physics_process(delta: float) -> void:
	_zoom.avanzar(delta, objetivo.parado())
	_colocarse(_sacudida(delta))


func _colocarse(sacudida: Vector3) -> void:
	var cuanto := _zoom.cuanto()
	# En proporción y no en metros, para que cada muesca de la rueda acerque lo mismo a la vista.
	var distancia := _distancia * pow(ajustes.cerca_distancia / _distancia, cuanto)
	var giro := Basis(_orientacion.slerp(_orientacion_de_cerca, cuanto))
	var desde_la_cabeza := giro * (Vector3.BACK + _descentrado * (1.0 - cuanto)) * distancia
	var donde := objetivo.global_position + Vector3.UP * (ajustes.cerca_altura - _bajada) + desde_la_cabeza
	global_transform = Transform3D(giro, donde + giro * sacudida)


## Lo que se aparta la cámara de su sitio por un golpe: a los lados y arriba o abajo, cada vez menos.
func _sacudida(delta: float) -> Vector3:
	_temblor = move_toward(_temblor, 0.0, delta / ajustes.temblor_duracion)
	var cuanto := ajustes.temblor_tamano * _fuerza_del_temblor * _temblor * _temblor
	return Vector3(randf_range(-cuanto, cuanto), randf_range(-cuanto, cuanto), 0.0)


## Parte del recorrido del zoom que pide un gesto; en negativo, aleja. Cero si no es un gesto de zoom.
func _lo_que_acerca(evento: InputEvent) -> float:
	# Con la tecla mantenida se sigue moviendo.
	if evento.is_action_pressed(&"acercar", true):
		return ajustes.por_muesca
	if evento.is_action_pressed(&"alejar", true):
		return -ajustes.por_muesca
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
