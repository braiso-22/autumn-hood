class_name Derribo
extends RefCounted
## Regla del culetazo: el rato que se pasa en el suelo. Si le dan otra vez antes de levantarse, vuelve a empezar.
## No sabe nada de nodos ni de quién le ha dado.

var _ajustes: AjustesJugador
var _suelo := 0.0


func _init(ajustes: AjustesJugador) -> void:
	_ajustes = ajustes


func en_el_suelo() -> bool:
	return _suelo > 0.0


func caer() -> void:
	_suelo = _ajustes.derribo_en_el_suelo


func avanzar(delta: float) -> void:
	_suelo = maxf(_suelo - delta, 0.0)
