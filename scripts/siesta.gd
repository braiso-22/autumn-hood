class_name Siesta
extends Marker3D
## El personaje empieza la partida dormido aquí, mirando hacia donde mire este nodo, con la cámara cerca.
## Se despierta con la primera tecla de moverse, usar, correr o patear. Hasta que no se pone de pie no se le puede mover.

## Empieza a despertarse.
signal despierta

const DORMIDO := &"dormido"
const DESPERTAR := &"despertar"
const LO_DESPIERTA: Array[StringName] = [
	&"mover_arriba", &"mover_abajo", &"mover_izquierda", &"mover_derecha", &"accion_principal", &"correr", &"patada",
]

@export var jugador: Jugador
@export var camara: CamaraSeguimiento
@export var ojos: Pestaneo
## Lo cerca que está la cámara mientras duerme: 0 es la vista de juego y 1, el zoom al máximo.
@export_range(0.0, 1.0, 0.01) var zoom := 0.75
## Cuánto más abajo de la cabeza mira la cámara, porque está sentado: con más, sale más arriba en la pantalla.
@export_range(0.0, 1.5, 0.01, "suffix:m") var bajada := 0.65
## Lo que tarda la cámara en volver a la vista de juego.
@export_range(0.1, 10.0, 0.1, "suffix:s") var al_alejarse := 2.0
@export_range(0.01, 3.0, 0.01, "suffix:s") var al_abrir_los_ojos := 0.4


func _ready() -> void:
	jugador.colocar(global_position, global_rotation.y)
	jugador.actuar(DORMIDO)
	camara.encuadrar(zoom, bajada)
	ojos.dormir()


func _unhandled_input(evento: InputEvent) -> void:
	if LO_DESPIERTA.any(func(accion: StringName) -> bool: return evento.is_action_pressed(accion)):
		get_viewport().set_input_as_handled()
		set_process_unhandled_input(false)
		_despertar()


func _despertar() -> void:
	despierta.emit()
	jugador.actuar(DESPERTAR)
	ojos.despertar(al_abrir_los_ojos)
	camara.alejarse(al_alejarse)
	await jugador.actuacion_acabada
	jugador.liberar()
