class_name CampoDeTiro
extends Node3D
## Campo de entrenamiento: cae una bellota en la tierra y hay que meterla en la portería del fondo. En cuanto se ve en qué
## acaba un tiro, cae otra, y la chutada se queda un rato por el campo.
## Al césped no se puede pasar. Lo que haya de por medio, una roca o un portero, se pone en la escena.

signal gol

## Lo que se deja pasar de la portería antes de darla por perdida, porque el gol se cuenta al salir por detrás.
const PASADA := 1.5

@export var bellota: PackedScene
@export var porteria: Porteria
@export var festejo: Festejo
## Donde cae la bellota.
@export var caida: Node3D
## Lo que tarda en empezar a caer otra.
@export_range(0.01, 10.0, 0.01, "suffix:s") var espera := 0.1
## Lo que se quedan por el campo las ya chutadas, así que puede haber varias a la vez.
@export_range(0.5, 60.0, 0.5, "suffix:s") var dura_chutada := 8.0
@export_group("Tiro fallado")
## Medio ancho de la portería, más lo que aún puede rebotar hacia dentro.
@export_range(0.1, 20.0, 0.1, "suffix:m") var entra_hasta := 2.2
## Desde la tierra hacia la portería, a partir de aquí ya no se llega a la bellota.
@export_range(0.1, 10.0, 0.05, "suffix:m") var linde := 1.6
@export_range(0.1, 20.0, 0.1, "suffix:m") var medio_ancho := 5.6
## Si en el césped avanza más despacio que esto, no llega.
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var rapidez_minima := 1.0

## La que está por chutar o en camino. Las de antes siguen por ahí, pero ya no se miran.
var _bellota: Proyectil
var _marcado := false

# Un temporizador propio, y no uno del árbol, para que se pare con la zona cuando se sale de ella.
@onready var _reloj := Timer.new()


func _ready() -> void:
	_reloj.one_shot = true
	_reloj.timeout.connect(_soltar_bellota)
	add_child(_reloj)
	porteria.gol.connect(_al_entrar)
	_reloj.start(espera)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_bellota) or not _bellota.en_el_suelo() or not _ya_esta():
		return
	_bellota.durar(dura_chutada)
	_bellota = null
	_reloj.start(espera)


## Ya no hay que esperar a ver qué hace: se va por un lado, ha pasado de la portería, dentro o fuera, o, ya en el césped, vuelve o se
## está parando.
func _ya_esta() -> bool:
	var donde := to_local(_bellota.global_position)
	var va := _bellota.linear_velocity * global_basis
	var falta := donde.z - porteria.position.z
	if absf(donde.x) > medio_ancho or falta < -PASADA:
		return true
	if va.z > -rapidez_minima:
		return donde.z < -linde
	return falta > 0.0 and absf(donde.x - va.x / va.z * falta) > entra_hasta


func _soltar_bellota() -> void:
	_bellota = bellota.instantiate()
	add_child(_bellota)
	_bellota.caer_en(caida.global_position)


## Vale la que se acaba de chutar y también una de las de antes, si otra la empuja dentro.
func _al_entrar() -> void:
	festejo.celebrar(not _marcado)
	_marcado = true
	gol.emit()
