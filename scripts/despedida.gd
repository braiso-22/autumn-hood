class_name Despedida
extends Node3D
## Norma se va al pueblo al atardecer, antes de que empiece la partida. Lo que pasa y cuándo está en la animación: aquí solo se empieza, se salta
## y se avisa de que ha acabado. Al final, con ella vista o saltada, todo queda igual y este nodo desaparece.

signal acabada

const ESCENA := &"despedida"

@export var animacion: AnimationPlayer
@export var camara: CamaraSeguimiento
## Desde dónde se ve.
@export var vista: Node3D
## Lo que tarda la cámara en acercarse al que duerme.
@export_range(0.1, 10.0, 0.1, "suffix:s") var al_acercarse := 2.5
## Lo que tarda en quedarse a negro si se salta.
@export_range(0.05, 3.0, 0.05, "suffix:s") var al_saltar := 0.3


func _ready() -> void:
	hide()
	set_process_unhandled_input(false)
	animacion.animation_finished.connect(_acabar.unbind(1))


func _unhandled_input(evento: InputEvent) -> void:
	if not Siesta.lo_despierta(evento):
		return
	get_viewport().set_input_as_handled()
	# Mientras se aclara la pantalla no se salta: sería el mismo gesto con el que se ha elegido empezar.
	if not Viaje.visible:
		saltar()


func empezar() -> void:
	show()
	camara.ver_desde(vista, 0.0)
	animacion.play(ESCENA)
	set_process_unhandled_input(true)


func saltar() -> void:
	set_process_unhandled_input(false)
	# Que no acabe por su cuenta mientras se funde a negro.
	animacion.pause()
	Viaje.a_oscuras(al_saltar, _ir_al_final)


## La animación decide cuándo.
func acercarse() -> void:
	camara.volver(al_acercarse)


func _ir_al_final() -> void:
	animacion.seek(animacion.current_animation_length, true)
	camara.volver(0.0)
	_acabar()


func _acabar() -> void:
	acabada.emit()
	queue_free()
