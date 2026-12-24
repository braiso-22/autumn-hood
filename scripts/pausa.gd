class_name Pausa
extends Node
## Escape para el juego y abre el menú, y también sirve para volver.
## Funciona con el juego parado, así que su modo de proceso en la escena es «Always».

const TECLA := &"ui_cancel"

@export var menu: Menu


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed(TECLA):
		return
	if menu.visible:
		if not menu.volver():
			menu.cerrar()
	elif _se_puede_abrir():
		menu.abrir()
	else:
		return
	get_viewport().set_input_as_handled()


## Ni con el juego ya parado por otra cosa, ni a medio cambiar de zona.
func _se_puede_abrir() -> bool:
	return not get_tree().paused and not Viaje.visible
