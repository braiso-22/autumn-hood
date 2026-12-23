class_name Zoom
extends RefCounted
## Regla del zoom: solo se puede acercar con el personaje parado, y al echar a andar se pierde.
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


## En negativo, aleja. Lo que se pida andando se olvida en el siguiente paso.
func acercar(cantidad: float) -> void:
	_pedido = clampf(_pedido + cantidad, 0.0, 1.0)


func avanzar(delta: float, parado: bool) -> void:
	if not parado:
		_pedido = 0.0
	var rapidez := _ajustes.rapidez_al_acercar if parado else _ajustes.rapidez_al_volver
	_cuanto = lerpf(_cuanto, _pedido, 1.0 - exp(-rapidez * delta))
	if absf(_cuanto - _pedido) < IMPERCEPTIBLE:
		_cuanto = _pedido
