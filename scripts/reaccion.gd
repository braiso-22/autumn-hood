class_name Reaccion
extends Node3D
## Lo que hace una cosa del mundo al patearla: suena a lo que es y, si puede, tiembla. Siempre vuelve a quedar como estaba.
## Solo mueve lo que se ve; lo que choca se queda quieto. El eje sobre el que se inclina es el origen de este nodo.

## Un castañazo que hace temblar lo de alrededor. La fuerza va de 0 a 1.
signal retumba(fuerza: float, segundos: float)

## Por debajo de esto, en parte de un castañazo, se da por parada.
const QUIETA := 0.01
## Para que cada cosa suelta bote a su aire.
const DESFASE := 1.7
const GRAVEDAD := 9.8

@export var ajustes: AjustesReaccion
## Lo que se mueve entero.
@export var piezas: Array[Node3D] = []
## Lo que, además, bota por su cuenta: unos tazones, unas puertas.
@export var sueltas: Array[Node3D] = []

var _en_reposo: Dictionary[Node3D, Transform3D] = {}
## Hacia dónde se inclina y cuánto, en radianes, en los ejes X y Z de este nodo.
var _inclinacion := Vector2.ZERO
var _velocidad := Vector2.ZERO
var _altura := 0.0
var _subida := 0.0
## Lo que bota lo suelto: 1 con un castañazo, y cada vez menos.
var _bote := 0.0
var _tiempo := 0.0


func _ready() -> void:
	for pieza: Node3D in piezas + sueltas:
		_en_reposo[pieza] = pieza.transform
	set_physics_process(false)


func reaccionar(impulso: Vector3, fuerte: bool) -> void:
	_sonar(ajustes.sonido_fuerte if fuerte else ajustes.sonido_flojo)
	_mover(global_basis.inverse() * impulso, 1.0 if fuerte else ajustes.parte_floja)
	if fuerte and ajustes.retumbo_fuerza > 0.0:
		retumba.emit(ajustes.retumbo_fuerza, ajustes.retumbo_segundos)


## Por culpa de otro: la fuerza va de 0 a 1. No salta ni hace temblar a los demás.
func temblar(fuerza: float) -> void:
	if ajustes.sonido_al_temblar:
		_sonar(ajustes.sonido_al_temblar, linear_to_db(fuerza))
	_mover(Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU), fuerza * ajustes.parte_floja, false)
	_bote = maxf(_bote, fuerza)


func _mover(hacia: Vector3, cuanto: float, salta := true) -> void:
	if _en_reposo.is_empty():
		return
	# Se suma a lo que ya se movía, para que una patada tras otra no dé tirones.
	_velocidad += Vector2(hacia.x, hacia.z).normalized() * cuanto * ajustes.inclinacion * ajustes.temblor
	_bote = maxf(_bote, cuanto)
	if salta and is_zero_approx(_altura):
		_subida = sqrt(2.0 * GRAVEDAD * ajustes.salto * cuanto)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	_tiempo += delta
	_velocidad -= (_inclinacion * ajustes.temblor ** 2 + _velocidad * 2.0 * ajustes.calma) * delta
	_inclinacion += _velocidad * delta
	_subida -= GRAVEDAD * delta
	_altura = maxf(_altura + _subida * delta, 0.0)
	_bote *= exp(-ajustes.calma * delta)
	var se_inclina := maxf(_inclinacion.length(), _velocidad.length() / ajustes.temblor) > ajustes.inclinacion * QUIETA
	if not se_inclina and is_zero_approx(_altura) and _bote < QUIETA:
		_parar()
	_colocar()


func _parar() -> void:
	_inclinacion = Vector2.ZERO
	_velocidad = Vector2.ZERO
	_subida = 0.0
	_bote = 0.0
	set_physics_process(false)


func _colocar() -> void:
	var giro := Basis.IDENTITY
	if not _inclinacion.is_zero_approx():
		giro = Basis(Vector3(_inclinacion.y, 0.0, -_inclinacion.x).normalized(), _inclinacion.length())
	var movimiento := Transform3D(giro, Vector3.UP * _altura)
	for pieza in _en_reposo:
		var suya := movimiento
		var orden := sueltas.find(pieza)
		if orden >= 0:
			suya = suya.translated_local(ajustes.bote_de_lo_suelto * _bote * absf(sin(_tiempo * ajustes.temblor * 0.5 + orden * DESFASE)))
		# Su padre puede moverse por otro lado, como las puertas al abrirse: el movimiento se pasa a los ejes de ahora.
		var padre: Node3D = pieza.get_parent()
		var ejes := global_transform.affine_inverse() * padre.global_transform
		pieza.transform = ejes.affine_inverse() * suya * ejes * _en_reposo[pieza]


## Uno por patada, para que el siguiente no corte la cola del anterior.
func _sonar(sonido: AudioStream, mas := 0.0) -> void:
	var golpe := AudioStreamPlayer3D.new()
	golpe.stream = sonido
	golpe.volume_db = ajustes.volumen + mas
	golpe.pitch_scale = 1.0 + randf_range(-1.0, 1.0) * ajustes.variacion_de_tono
	golpe.unit_size = 14.0
	golpe.bus = &"Golpes"
	golpe.finished.connect(golpe.queue_free)
	add_child(golpe)
	golpe.play()
