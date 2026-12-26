class_name Sacudida
extends Node3D
## Lo que hace un árbol al patearlo: menea la copa, suelta hojas y suena. El tronco no se mueve.
## Va donde el tronco sale del suelo.
## Las hojas y los sonidos se crean con cada patada, porque hay cientos de árboles y casi ninguno se patea.

## Por debajo de esto, la copa se da por parada.
const QUIETA := 0.0005

@export var ajustes: AjustesSacudida
## Las mallas de la copa, hermanas de este nodo.
@export var copa: Array[MeshInstance3D] = []
## Un EstallidoDeHojas, con el golpe en la madera en un nodo «Madera».
@export var hojas: PackedScene

## Hacia dónde se inclina y cuánto, en radianes, en los ejes X y Z del árbol.
var _inclinacion := Vector2.ZERO
var _velocidad := Vector2.ZERO
var _en_reposo: Array[Transform3D] = []


func _ready() -> void:
	for malla in copa:
		_en_reposo.append(malla.transform)
	set_physics_process(false)


func sacudir(impulso: Vector3, fuerte: bool) -> void:
	var hacia := global_basis.inverse() * impulso
	var cuanto := ajustes.inclinacion_fuerte if fuerte else ajustes.inclinacion_floja
	# Se suma a lo que ya se movía, para que una patada tras otra no dé tirones.
	_velocidad += Vector2(hacia.x, hacia.z).normalized() * cuanto * ajustes.temblor
	set_physics_process(true)
	_soltar_hojas(fuerte)


## Un muelle que va y viene hasta pararse.
func _physics_process(delta: float) -> void:
	_velocidad -= (_inclinacion * ajustes.temblor ** 2 + _velocidad * 2.0 * ajustes.calma) * delta
	_inclinacion += _velocidad * delta
	if _inclinacion.length() < QUIETA and _velocidad.length() < QUIETA * ajustes.temblor:
		_inclinacion = Vector2.ZERO
		_velocidad = Vector2.ZERO
		set_physics_process(false)
	_inclinar()


## Gira por donde el tronco entra en la copa, para que no se separen.
func _inclinar() -> void:
	var giro := Basis.IDENTITY
	if not _inclinacion.is_zero_approx():
		giro = Basis(Vector3(_inclinacion.y, 0.0, -_inclinacion.x).normalized(), _inclinacion.length())
	var eje := Vector3(position.x, _caja().position.y, position.z)
	for i in copa.size():
		copa[i].transform = Transform3D(giro, eje - giro * eje) * _en_reposo[i]


func _soltar_hojas(fuerte: bool) -> void:
	var caen: EstallidoDeHojas = hojas.instantiate()
	var madera: AudioStreamPlayer3D = caen.get_node(^"Madera")
	var cuantas := ajustes.hojas_fuerte if fuerte else ajustes.hojas_floja
	var caja := _caja()
	caen.amount = randi_range(cuantas.x, cuantas.y)
	caja.size.y *= ajustes.franja
	caen.position = caja.get_center() - position
	caen.emission_box_extents = caja.size / 2.0
	# Tardan en deshacerse lo que tardan en llegar al suelo.
	caen.lifetime = sqrt(2.0 * caen.position.y * global_basis.get_scale().y / -caen.gravity.y)
	madera.pitch_scale = (ajustes.tono_fuerte if fuerte else ajustes.tono_flojo) + randf_range(-1.0, 1.0) * ajustes.variacion_de_tono
	if not fuerte:
		madera.volume_db += ajustes.volumen_flojo
		caen.sonido.volume_db += ajustes.volumen_flojo
	add_child(caen)
	caen.acabado.connect(caen.queue_free)
	madera.play()
	caen.soltar(Vector3.ZERO)


## Lo que ocupa la copa en reposo.
func _caja() -> AABB:
	return _en_reposo[0] * copa[0].get_aabb()
