class_name Zoom
extends RefCounted
## Regla del zoom: en marcha solo se puede acercar hasta un tope. Lo que pase de ahí es para mirar con el personaje parado.
## No sabe nada de gestos, de cámaras ni de nodos.

## Diferencia que ya no se nota: a partir de ahí se da por alcanzado lo pedido.
const IMPERCEPTIBLE := 0.0005

var _ajustes: AjustesCamara
var _pedido := 0.0
var _cuanto := 0.0


func _init(ajustes: AjustesCamara) -> void:
	_ajustes = ajustes


## De 0, vista de juego, a 1, lo más cerca.
func cuanto() -> float:
	return _cuanto


## En negativo, aleja. Lo que en marcha pase del tope se olvida en el siguiente paso.
func acercar(cantidad: float) -> void:
	_pedido = clampf(_pedido + cantidad, 0.0, 1.0)


## De golpe, sin acercarse poco a poco. El tope en marcha vale igual.
func poner(recorrido: float) -> void:
	_pedido = clampf(recorrido, 0.0, 1.0)
	_cuanto = _pedido


func avanzar(delta: float, parado: bool) -> void:
	var tope := 1.0 if parado else _ajustes.tope_en_marcha
	_pedido = minf(_pedido, tope)
	var rapidez := _ajustes.rapidez_al_volver if _cuanto > tope else _ajustes.rapidez_al_acercar
	_cuanto = lerpf(_cuanto, _pedido, 1.0 - exp(-rapidez * delta))
	if absf(_cuanto - _pedido) < IMPERCEPTIBLE:
		_cuanto = _pedido
