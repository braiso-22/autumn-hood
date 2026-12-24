class_name Escondido
extends Node
## Esconde el interactuable del que cuelga dentro de otra cosa. Cuando se le pide, su destello sale de ella
## de un salto y se posa en el suelo, un poco más allá, y ya se puede usar.

signal toca_el_suelo

const CAPA_DEL_MUNDO := 1

@export var dentro_de: Node3D
## Lo que se ve además del destello, y que se mueve con él. Vacío si solo hay destello.
@export var dibujo: Node3D
## Lo que sube el destello antes de caer.
@export_range(0.0, 5.0, 0.05, "suffix:m") var salto := 1.0
@export_range(0.05, 3.0, 0.05, "suffix:s") var duracion := 1.1
## Lo lejos que cae, si nada se lo impide.
@export_range(0.0, 5.0, 0.05, "suffix:m") var alcance := 1.3
## Lo que se separa de aquello con lo que choque.
@export_range(0.0, 2.0, 0.05, "suffix:m") var margen := 0.4
## Lo que sube al botar en el suelo.
@export_range(0.0, 1.0, 0.01, "suffix:m") var rebote := 0.16
## Lo que dura el bote. Es lo que hay entre los dos primeros golpes del sonido de la llave, en fuentes/sonidos/llave.py.
@export_range(0.05, 1.0, 0.01, "suffix:s") var rebote_duracion := 0.17

var _fuera := false

@onready var _interactuable: Interactuable = get_parent()
@onready var _posado := _interactuable.sitio_del_aviso


## Hace salir algo que se coge, con un Escondido y un Recogible. Va a parar a la mochila de ese jugador y se queda en el mundo,
## colgado de «padre», aunque desaparezca aquello de lo que sale.
static func soltar(escena: PackedScene, de: Node3D, padre: Node, jugador: Jugador, impulso: Vector3) -> void:
	var nuevo: Interactuable = escena.instantiate()
	var escondido: Escondido = nuevo.get_node(^"Escondido")
	var recogible: Recogible = nuevo.get_node(^"Recogible")
	escondido.dentro_de = de
	recogible.recogido.connect(jugador.guardar)
	padre.add_child(nuevo)
	escondido.salir(impulso)


func _ready() -> void:
	_interactuable.encendido = false
	# Hasta que no se pose no se tiene a mano, aunque ya destelle.
	_interactuable.monitorable = false
	if dibujo:
		dibujo.hide()


## Solo la primera vez. Cae hacia donde va el impulso.
func salir(impulso: Vector3) -> void:
	if _fuera:
		return
	_fuera = true
	var desde := dentro_de.global_position
	_interactuable.global_position = _suelo_bajo(_hasta_donde_cabe(desde, impulso))
	var dentro := _interactuable.to_local(desde)
	_mover(0.0, dentro, salto)
	_interactuable.encender()
	if dibujo:
		dibujo.show()
	var caida := create_tween()
	caida.tween_method(_mover.bind(dentro, salto), 0.0, 1.0, duracion)
	caida.tween_callback(toca_el_suelo.emit)
	caida.tween_method(_mover.bind(_posado, rebote), 0.0, 1.0, rebote_duracion)
	caida.tween_property(_interactuable, ^"monitorable", true, 0.0)


## «avance» va de 0, donde empieza, a 1, posado. A mitad de camino está «sube» metros por encima de la línea recta.
func _mover(avance: float, desde: Vector3, sube: float) -> void:
	var arco := 4.0 * sube * avance * (1.0 - avance)
	_interactuable.sitio_del_aviso = desde.lerp(_posado, avance) + Vector3.UP * arco
	if dibujo:
		dibujo.position = _interactuable.sitio_del_aviso - _posado


func _hasta_donde_cabe(desde: Vector3, impulso: Vector3) -> Vector3:
	var rumbo := Vector3(impulso.x, 0.0, impulso.z).normalized()
	var hay := desde.distance_to(_choque(desde, desde + rumbo * (alcance + margen)))
	return desde + rumbo * maxf(hay - margen, 0.0)


func _suelo_bajo(desde: Vector3) -> Vector3:
	return _choque(desde, desde + Vector3.DOWN * 20.0)


## Dónde da con el mundo quien vaya en línea recta. Si no da con nada, donde quería llegar.
func _choque(desde: Vector3, hasta: Vector3) -> Vector3:
	var rayo := PhysicsRayQueryParameters3D.create(desde, hasta, CAPA_DEL_MUNDO)
	var choque := _interactuable.get_world_3d().direct_space_state.intersect_ray(rayo)
	return choque.position if choque else hasta
