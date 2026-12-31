class_name Panoramica
extends Camera3D
## La vista del menú de inicio: gira despacio sobre sí misma con el juego parado. Al empezar, funde a negro y deja paso a la cámara del juego.
## Funciona con el juego parado, así que su modo de proceso en la escena es «Always».

## Se ha elegido empezar, y con la pantalla a negro ya está puesta la cámara del juego.
signal acabada

@export var menu: Menu
@export var camara_del_juego: Camera3D
@export_file("*.tscn") var minijuegos: String
## Lo que tarda en dar una vuelta entera.
@export_range(5.0, 600.0, 1.0, "suffix:s") var vuelta := 120.0
## Lo que tarda en quedarse a negro.
@export_range(0.1, 5.0, 0.1, "suffix:s") var al_irse := 0.8


func _ready() -> void:
	make_current()
	menu.elegido.connect(Viaje.a_oscuras.bind(al_irse, _empezar))
	menu.segundo_elegido.connect(Viaje.empezar_en.bind(minijuegos, al_irse))
	# Cuando ya esté todo en su sitio, que el juego se para.
	menu.abrir.call_deferred()


func _process(delta: float) -> void:
	global_rotate(Vector3.UP, -TAU * delta / vuelta)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"ui_cancel") and menu.volver():
		get_viewport().set_input_as_handled()


func _empezar() -> void:
	camara_del_juego.make_current()
	menu.cerrar()
	menu.queue_free()
	acabada.emit()
	queue_free()
