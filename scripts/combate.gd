class_name Combate
extends Node3D
## Lleva el principio y el final de la pelea con el gigante, y lo que cambia en el bosque. No sabe pelear.
## Si el personaje pierde, se desmaya, despierta un poco antes y la pelea empieza de nuevo.
## Con el objeto que hace falta, los bichos desaparecen y, al pasar de donde está este nodo hacia su -Z, cae el gigante.

## El gigante ha llegado al suelo.
signal empezado
signal acabado
## La pelea ha acabado matándolo, y no huyendo él.
signal matado
## El personaje se ha desmayado y no queda nada de la pelea.
signal perdido
## Los bellotazos que le quedan al gigante, de cuántos y cuántos van en cada ronda.
signal vidas_cambiadas(quedan: int, total: int, por_ronda: int)
## Las caídas que le quedan al personaje y las que aguanta: cero si en esta pelea no se pierde.
signal vidas_del_personaje_cambiadas(quedan: int, total: int)
## El suelo ha temblado. La fuerza va de 0 a 1. Los segundos, lo que retumba; cero si es un golpe seco.
signal temblado(fuerza: float, segundos: float)

enum Momento { ANTES, SIN_BICHOS, PELEANDO, DESMAYO, DESPUES }

@export var jugador: Jugador
## Lo que hay que llevar para que aparezca.
@export var hace_falta: Objeto
@export var gigante: PackedScene
@export var guaridas: Array[Guarida] = []
## Donde cae, el primero, y adonde salta.
@export var sitios: Array[Marker3D] = []
@export var escape: Marker3D
## Donde despierta el personaje si pierde.
@export var despertar: Marker3D
@export_range(0.1, 5.0, 0.1, "suffix:s") var desmayo := 0.9
## Hasta dónde llega la pelea, en metros de la escena: x y z.
@export var zona := Rect2(-6.5, -46.0, 13.0, 13.5)
@export_group("Ajustes de cada camino")
@export var pacifico: AjustesGigante
@export var neutro: AjustesGigante
@export var malvado: AjustesGigante

var _momento := Momento.ANTES
var _ha_empezado := false
var _ajustes: AjustesGigante

@onready var _de_cada_camino: Dictionary[Maldad.Camino, AjustesGigante] = {
	Maldad.Camino.PACIFICO: pacifico,
	Maldad.Camino.NEUTRO: neutro,
	Maldad.Camino.MALVADO: malvado,
}


# La mochila llega con el personaje, después de que la zona entre en el árbol; por eso se mira en cada paso.
func _physics_process(_delta: float) -> void:
	match _momento:
		Momento.ANTES:
			if jugador.mochila.tiene(hace_falta):
				_momento = Momento.SIN_BICHOS
				for guarida in guaridas:
					guarida.apagar()
		Momento.SIN_BICHOS:
			if to_local(jugador.global_position).z < 0.0:
				_empezar()


## Los del camino que lleva el personaje. Null hasta que empieza la pelea.
func ajustes() -> AjustesGigante:
	return _ajustes


func _empezar() -> void:
	_momento = Momento.PELEANDO
	var nuevo: Gigante = gigante.instantiate()
	_ajustes = _de_cada_camino[jugador.maldad.camino()]
	nuevo.ajustes = _ajustes
	nuevo.zona = zona
	nuevo.escape = escape.global_position
	for sitio in sitios:
		nuevo.sitios.append(sitio.global_position)
	nuevo.temblor.connect(_al_temblar)
	nuevo.huido.connect(_al_huir)
	nuevo.muerto.connect(_al_morir)
	nuevo.vence.connect(_desmayar)
	nuevo.vidas_cambiadas.connect(vidas_cambiadas.emit)
	nuevo.vidas_del_personaje_cambiadas.connect(vidas_del_personaje_cambiadas.emit)
	add_child(nuevo)
	nuevo.caer_en(sitios[0].global_position)


## El primer temblor es el de la caída del cielo, y es el que tira el tronco.
func _al_temblar(fuerza: float, segundos: float) -> void:
	temblado.emit(fuerza, segundos)
	if not _ha_empezado:
		_ha_empezado = true
		empezado.emit()


func _desmayar() -> void:
	_momento = Momento.DESMAYO
	jugador.ocupar()
	Viaje.a_oscuras(desmayo, _volver_a_empezar)


## Se queda la resina que haya por el suelo.
func _volver_a_empezar() -> void:
	for algo in get_children():
		if algo is Gigante or algo is Proyectil:
			algo.queue_free()
	_ha_empezado = false
	jugador.colocar(despertar.global_position, despertar.global_rotation.y)
	jugador.liberar()
	_momento = Momento.SIN_BICHOS
	perdido.emit()


## Vuelven a salir solo si no se le ha matado.
func _al_huir() -> void:
	for guarida in guaridas:
		guarida.encender()
	_acabar()


func _al_morir() -> void:
	_acabar()
	matado.emit()


func _acabar() -> void:
	_momento = Momento.DESPUES
	acabado.emit()
