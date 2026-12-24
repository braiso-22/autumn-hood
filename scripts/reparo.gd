class_name Reparo
extends Node3D
## Un sitio en el que el personaje no se atreve a adentrarse: cuanto más avanza, más despacio, hasta que se para.
## Empieza donde está el nodo y sigue hacia su -Z. De lado y hacia atrás se mueve como siempre.
## Si algo le da valor, pasa sin frenarse hasta que se eche atrás.

## Ya no puede más: está a punto de pararse.
signal duda
## Se ha echado atrás.
signal desiste

## Lo que hay que echarse atrás para desistir, en veces lo que le quedaba al empezar a dudar.
const MARGEN := 2.0

@export var jugador: Jugador
## Hasta dónde llega como mucho.
@export_range(1.0, 50.0, 0.1, "suffix:m") var largo := 6.5
## Lo más rápido que se puede ir al entrar. De ahí baja hasta cero al final, así que quien viene más despacio tarda más en notarlo.
@export_range(0.1, 20.0, 0.1, "suffix:m/s") var rapidez_al_entrar := 9.0
## Lo que le falta para llegar al final cuando empieza a dudar.
@export_range(0.1, 20.0, 0.1, "suffix:m") var le_queda_al_dudar := 2.0

var _dudando := false
var _se_atreve := false


func _ready() -> void:
	# Antes que el jugador, para frenarlo en este mismo paso.
	process_physics_priority = -1


func _physics_process(_delta: float) -> void:
	var queda := largo + to_local(jugador.global_position).z
	if queda < largo and not _se_atreve:
		jugador.frenar_hacia(-global_basis.z, maxf(rapidez_al_entrar * queda / largo, 0.0))
	if not _dudando and queda < le_queda_al_dudar:
		_dudando = true
		duda.emit()
	elif _dudando and queda > le_queda_al_dudar * MARGEN:
		_dudando = false
		_se_atreve = false
		desiste.emit()


func atreverse() -> void:
	_se_atreve = true
