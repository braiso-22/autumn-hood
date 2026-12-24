class_name Guarida
extends Node3D
## Agujero del que sale un bicho. Cuida de uno solo: cuando muere, espera un poco y saca otro.

@export var bicho: PackedScene
## El fondo del agujero, donde aparece sin que se le vea.
@export var fondo: Node3D
## Hasta donde sale andando. Es el centro de la zona del bicho.
@export var salida: Node3D
@export_range(1.0, 50.0, 0.5, "suffix:m") var radio_de_la_zona := 6.0
## Lo que tarda en empezar a salir otro.
@export_range(0.1, 600.0, 0.5, "suffix:s") var espera := 4.0


func _ready() -> void:
	_sacar()


func _sacar() -> void:
	var nuevo: Bicho = bicho.instantiate()
	nuevo.radio_de_la_zona = radio_de_la_zona
	# Derecho aunque la guarida esté girada: el bicho se orienta solo.
	nuevo.transform = global_transform.affine_inverse() * Transform3D(Basis.IDENTITY, salida.global_position)
	nuevo.muerto.connect(_al_morir)
	add_child(nuevo)
	nuevo.salir_de(fondo.global_position)


func _al_morir() -> void:
	await get_tree().create_timer(espera, false, true).timeout
	_sacar()
