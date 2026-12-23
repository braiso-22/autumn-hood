class_name Dash
extends RefCounted
## Regla del dash: dura un momento y después tarda en recargarse. No sabe nada de teclas ni de nodos.

var direccion := Vector2.ZERO

var _duracion := 0.0
var _recarga := 0.0


func en_marcha() -> bool:
	return not is_zero_approx(_duracion)


func esta_listo() -> bool:
	return not en_marcha() and is_zero_approx(_recarga)


## La recarga empieza a contar cuando termina el dash. Si aún no está listo, no hace nada.
func empezar(hacia: Vector2, duracion: float, recarga: float) -> void:
	if not esta_listo():
		return
	direccion = hacia.normalized()
	_duracion = duracion
	_recarga = recarga


func avanzar(delta: float) -> void:
	if en_marcha():
		_duracion = maxf(_duracion - delta, 0.0)
	else:
		_recarga = maxf(_recarga - delta, 0.0)
