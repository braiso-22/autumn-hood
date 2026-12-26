class_name ManejoDePersona
extends Manejo
## Una persona, con las acciones del juego. Si juegan varias, cada una tiene las suyas: las mismas con algo detrás del nombre.

var _detras: String


func _init(detras := "") -> void:
	_detras = detras


func rumbo() -> Vector2:
	return Input.get_vector(_suya(&"mover_izquierda"), _suya(&"mover_derecha"), _suya(&"mover_arriba"), _suya(&"mover_abajo"))


func mantiene_correr() -> bool:
	return Input.is_action_pressed(_suya(&"correr"))


func pulsa(accion: StringName, evento: InputEvent) -> bool:
	var suya := _suya(accion)
	return InputMap.has_action(suya) and Input.is_action_just_pressed_by_event(suya, evento)


func _suya(accion: StringName) -> StringName:
	return accion if _detras.is_empty() else StringName(accion + _detras)
