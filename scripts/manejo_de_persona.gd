class_name ManejoDePersona
extends Manejo
## Una persona, con las acciones del juego. Si juegan varias, cada una tiene las suyas: las mismas con algo detrás del nombre.

var _detras: String


func _init(detras := "") -> void:
	_detras = detras


## Cada eje ignora por su cuenta lo que no llega al mínimo. Con «get_vector» solo, lo que marca un stick algo desviado se sumaría a las teclas y
## torcería el rumbo.
func rumbo() -> Vector2:
	var izquierda := _suya(&"mover_izquierda")
	var derecha := _suya(&"mover_derecha")
	var arriba := _suya(&"mover_arriba")
	var abajo := _suya(&"mover_abajo")
	var por_ejes := Vector2(Input.get_axis(izquierda, derecha), Input.get_axis(arriba, abajo))
	# El largo, el del stick entero: por ejes, en diagonal se quedaría corto.
	var largo := maxf(por_ejes.length(), Input.get_vector(izquierda, derecha, arriba, abajo).length())
	return por_ejes.normalized() * minf(largo, 1.0)


func mantiene_correr() -> bool:
	return Input.is_action_pressed(_suya(&"correr"))


func pulsa(accion: StringName, evento: InputEvent) -> bool:
	var suya := _suya(accion)
	return InputMap.has_action(suya) and Input.is_action_just_pressed_by_event(suya, evento)


func _suya(accion: StringName) -> StringName:
	return accion if _detras.is_empty() else StringName(accion + _detras)
