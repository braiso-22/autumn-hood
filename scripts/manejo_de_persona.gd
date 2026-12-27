class_name ManejoDePersona
extends Manejo
## Una persona, con las acciones del juego. Si juegan varias, cada una tiene las suyas: las mismas con algo detrás del nombre.

## El mando con el que se esté jugando en cada momento.
const EL_QUE_SE_USE := -2
## Lo que hace el motor pequeño del mando por cada parte del grande.
const SUAVE := 0.6

var _detras: String
var _mando: int
## Lo que está vibrando, y hasta cuándo, en milisegundos desde que se abrió el juego.
var _vibra := 0.0
var _vibra_hasta := 0


## Sin mando propio, con Controles.SIN_MANDO, no vibra nada.
func _init(detras := "", mando := EL_QUE_SE_USE) -> void:
	_detras = detras
	_mando = mando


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


## El mando solo hace una a la vez: una más floja no corta la que ya hay.
func vibrar(fuerza: float, segundos: float) -> void:
	var mando := Controles.mando() if _mando == EL_QUE_SE_USE else _mando
	var ahora := Time.get_ticks_msec()
	if mando == Controles.SIN_MANDO or (ahora < _vibra_hasta and fuerza < _vibra):
		return
	_vibra = fuerza
	_vibra_hasta = ahora + roundi(segundos * 1000.0)
	Input.start_joy_vibration(mando, fuerza * SUAVE, fuerza, segundos)


func _suya(accion: StringName) -> StringName:
	return accion if _detras.is_empty() else StringName(accion + _detras)
