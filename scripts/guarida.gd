class_name Guarida
extends Node3D
## Agujero del que sale un bicho. Cuida de uno solo: cuando muere, espera un poco y saca otro.

signal bicho_muerto

@export var bicho: PackedScene
## El fondo del agujero, donde aparece sin que se le vea.
@export var fondo: Node3D
## Hasta donde sale andando. Es el centro de la zona del bicho.
@export var salida: Node3D
@export_range(1.0, 50.0, 0.5, "suffix:m") var radio_de_la_zona := 6.0
## Lo que tarda en empezar a salir otro.
@export_range(0.1, 600.0, 0.5, "suffix:s") var espera := 4.0

var _vivo: Bicho

# Un temporizador propio, y no uno del árbol, para que se pare con la zona cuando se sale de ella.
@onready var _reloj := Timer.new()


func _ready() -> void:
	_reloj.one_shot = true
	_reloj.process_callback = Timer.TIMER_PROCESS_PHYSICS
	_reloj.timeout.connect(_sacar)
	add_child(_reloj)
	_sacar()


## No queda ni sale ningún bicho hasta que se encienda.
func apagar() -> void:
	_reloj.stop()
	if is_instance_valid(_vivo):
		_vivo.queue_free()


func encender() -> void:
	_sacar()


func _sacar() -> void:
	var nuevo: Bicho = bicho.instantiate()
	nuevo.radio_de_la_zona = radio_de_la_zona
	# Derecho aunque la guarida esté girada: el bicho se orienta solo.
	nuevo.transform = global_transform.affine_inverse() * Transform3D(Basis.IDENTITY, salida.global_position)
	nuevo.muerto.connect(_al_morir)
	_vivo = nuevo
	add_child(nuevo)
	nuevo.salir_de(fondo.global_position)


func _al_morir() -> void:
	bicho_muerto.emit()
	_reloj.start(espera)
