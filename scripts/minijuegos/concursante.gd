class_name Concursante
extends Node3D
## Un personaje en un minijuego: el de siempre, llevado por una persona o por un cerebro, con la ropa y la marca del suelo de su bando.

const TINTE := &"tinte"
## Cuánto se tiñe la ropa.
const TENIDA := 0.8
## Cada cuánto parpadea mientras está a salvo, en segundos.
const PARPADEO := 0.09
## Lo que tarda en desaparecer quien se queda fuera: lo que se le ve volar.
const SE_VA := 0.9

@export var jugador: Jugador
## Por donde se le puede dar una patada. Apagado mientras el juego no lo permita.
@export var golpeable: Golpeable
@export var marca: MeshInstance3D
@export var flecha: FlechaDePatada
## Lo que se tiñe.
@export var telas: Array[MeshInstance3D] = []
## Lo que usa los ajustes de la patada, que cambian de un juego a otro.
@export var con_ajustes_de_patada: Array[Node] = []
@export var quejido: AudioStreamPlayer3D
@export var cabeceo: Cabeceo
@export var modelo: Node3D
@export var vibracion: Vibracion

var datos: Participante
## Null si lo lleva una persona.
var cerebro: Cerebro
## Las que se enseñan encima de él. Ninguna si en este juego no hay.
var vidas := 0

var _a_salvo := 0.0
var _fuera := false


## Quién es ese personaje, o de quién es lo que se ha golpeado. Null si de nadie.
static func de(nodo: Node) -> Concursante:
	var sube := nodo
	while sube and not sube is Concursante:
		sube = sube.get_parent()
	return sube as Concursante


func preparar(quien: Participante, ajustes_de_la_patada: AjustesPatada) -> void:
	datos = quien
	jugador.manejo = quien.aparato.manejo() if quien.es_persona() else ManejoDeNpc.new()
	for nodo in con_ajustes_de_patada:
		nodo.set(&"ajustes", ajustes_de_la_patada)
	marca.mesh = quien.distintivo.aro(0.62, 0.13)
	marca.material_override = quien.distintivo.pintura(0.85)
	flecha.pintar(quien.distintivo)
	for tela in telas:
		var tenida: ShaderMaterial = tela.material_override.duplicate()
		tenida.set_shader_parameter(TINTE, Color(quien.distintivo.color, TENIDA))
		tela.material_override = tenida
	golpeable.monitorable = false


## A los suyos no les puede dar, y a sí mismo tampoco.
func puede_patear_a(rivales: Array[Concursante], todos: Array[Concursante]) -> void:
	var intocables: Array[Golpeable] = []
	for otro in todos:
		if not otro in rivales:
			intocables.append(otro.golpeable)
	(jugador.get_node(^"Patada") as Patada).intocables = intocables


func es_rival(otro: Concursante) -> bool:
	return datos.bando != otro.datos.bando


func sitio() -> Vector3:
	return jugador.global_position


## Congelado también: no se le puede volver a dar.
func a_salvo() -> bool:
	return _a_salvo > 0.0 or jugador.congelado()


func fuera() -> bool:
	return _fuera


## Se queda fuera de la partida: acaba de volar y desaparece.
func retirarse() -> void:
	_fuera = true
	if cerebro:
		cerebro.parar()
		cerebro = null
	golpeable.set_deferred(&"monitorable", false)
	marca.hide()
	var paso := create_tween()
	paso.tween_interval(SE_VA)
	paso.tween_callback(jugador.ocupar)
	paso.tween_property(modelo, ^"scale", Vector3.ONE * 0.01, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	paso.tween_callback(_desaparecer)


## Un rato en el que no le vuelven a dar.
func ponerse_a_salvo(segundos: float) -> void:
	_a_salvo = segundos


## Le han dado una patada: se queda como si se hubiera cansado. Si ya lo estaba no empieza de nuevo, para que se pueda escapar.
func cansar() -> bool:
	if jugador.aguante.cansado():
		return false
	jugador.cansar()
	quejido.play()
	vibracion.recibir_patada()
	return true


func volar(empujon: Vector3) -> void:
	jugador.derribar(empujon)
	quejido.play()


## Sin cuerpo, para que nadie tropiece con él.
func _desaparecer() -> void:
	jugador.hide()
	jugador.collision_layer = 0
	jugador.process_mode = Node.PROCESS_MODE_DISABLED


func _process(delta: float) -> void:
	if _a_salvo <= 0.0 or _fuera:
		return
	_a_salvo = maxf(_a_salvo - delta, 0.0)
	modelo.visible = _a_salvo == 0.0 or fmod(_a_salvo, PARPADEO * 2.0) < PARPADEO
