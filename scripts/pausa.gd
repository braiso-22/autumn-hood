class_name Pausa
extends Node
## Escape, o Start en el mando, para el juego y abre el menú, y también sirve para volver. Si el mando se desconecta, o el
## juego deja de ser la ventana de delante, se abre solo.
## Funciona con el juego parado, así que su modo de proceso en la escena es «Always».

const TECLA := &"pausa"
## Con el menú abierto también se vuelve con esta. En el mando es la de la patada, así que no puede abrirlo.
const VOLVER := &"ui_cancel"

@export var menu: Menu


func _ready() -> void:
	Controles.mando_perdido.connect(_parar)


func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_parar()


func _unhandled_input(evento: InputEvent) -> void:
	var pausa := evento.is_action_pressed(TECLA)
	if menu.visible and (pausa or evento.is_action_pressed(VOLVER)):
		if not menu.volver():
			menu.cerrar()
	elif pausa and _se_puede_abrir():
		menu.abrir()
	else:
		return
	get_viewport().set_input_as_handled()


## Las zonas guardadas también se enteran, pero no están en el árbol.
func _parar() -> void:
	if is_inside_tree() and _se_puede_abrir():
		menu.abrir()


## Ni con el juego ya parado por otra cosa, ni a medio cambiar de zona.
func _se_puede_abrir() -> bool:
	return not get_tree().paused and not Viaje.visible
