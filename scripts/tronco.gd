class_name Tronco
extends Node3D
## Un árbol viejo que se desploma y corta el paso, y que más tarde se rompe. Hasta que cae no está.
## Cae hacia su +X.

@export var arbol: Node3D
@export var muro: CollisionShape3D
@export var crujido: AudioStreamPlayer3D
@export var hojas: EstallidoDeHojas
@export_range(0.1, 5.0, 0.05, "suffix:s") var tarda := 0.9


func _ready() -> void:
	quitar()


## Como si nunca hubiera caído.
func quitar() -> void:
	hide()
	muro.set_deferred(&"disabled", true)


func caer() -> void:
	show()
	arbol.show()
	muro.set_deferred(&"disabled", false)
	arbol.rotation.z = 0.0
	var caida := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	caida.tween_property(arbol, ^"rotation:z", -PI / 2.0, tarda).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	crujido.play()


func romper() -> void:
	muro.set_deferred(&"disabled", true)
	arbol.hide()
	crujido.play()
	hojas.soltar(Vector3.UP * 2.0)
