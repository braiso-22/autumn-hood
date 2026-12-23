class_name TramaAlTapar
extends Node
## Vuelve de trama de cómic lo que quede entre la cámara y el personaje, y lo deja entero al salir de detrás.
## Vale para cualquier nodo del grupo «se_transparenta» cuyos materiales usen shaders/trama.gdshaderinc.

const GRUPO := &"se_transparenta"
const TRAMA := &"oculto"

@export var camara: Camera3D
@export var objetivo: Node3D
## Medidas del cuerpo que hay que dejar a la vista.
@export_range(0.1, 5.0, 0.05, "suffix:m") var alto := 1.2
@export_range(0.1, 5.0, 0.05, "suffix:m") var ancho := 0.7
## Lo que tarda la trama en aparecer o en irse.
@export_range(0.01, 2.0, 0.01, "suffix:s") var transicion := 0.18

var _obstaculos: Array[Obstaculo] = []


func _ready() -> void:
	for nodo: Node3D in get_tree().get_nodes_in_group(GRUPO):
		_obstaculos.append(Obstaculo.new(nodo))


func _physics_process(delta: float) -> void:
	var ojo := camara.global_position
	var cuerpo := _puntos_del_cuerpo()
	for obstaculo in _obstaculos:
		var trama := move_toward(obstaculo.trama, 1.0 if obstaculo.tapa(ojo, cuerpo) else 0.0, delta / transicion)
		if trama != obstaculo.trama:
			obstaculo.poner_trama(trama)


func _puntos_del_cuerpo() -> PackedVector3Array:
	var lado := camara.global_basis.x * ancho / 2.0
	var puntos := PackedVector3Array()
	for altura: float in [0.1, 0.5, 1.0]:
		var centro := objetivo.global_position + Vector3.UP * alto * altura
		puntos.append_array([centro - lado, centro, centro + lado])
	return puntos


## Algo que puede tapar al personaje. No se mueve, así que sus volúmenes se calculan una sola vez.
class Obstaculo:
	var trama := 0.0
	var _mallas: Array[MeshInstance3D] = []
	## Por cada malla, lo que lleva el elipsoide que la envuelve a una esfera de radio 1.
	var _a_esfera: Array[Transform3D] = []

	func _init(nodo: Node3D) -> void:
		for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
			var caja := malla.get_aabb()
			var elipsoide := malla.global_transform * Transform3D(Basis.from_scale(caja.size / 2.0), caja.get_center())
			_mallas.append(malla)
			_a_esfera.append(elipsoide.affine_inverse())

	func tapa(ojo: Vector3, cuerpo: PackedVector3Array) -> bool:
		for a_esfera in _a_esfera:
			var desde := a_esfera * ojo
			for punto in cuerpo:
				if Geometry3D.get_closest_point_to_segment(Vector3.ZERO, desde, a_esfera * punto).length_squared() < 1.0:
					return true
		return false

	func poner_trama(valor: float) -> void:
		trama = valor
		for malla in _mallas:
			malla.set_instance_shader_parameter(TRAMA, valor)
