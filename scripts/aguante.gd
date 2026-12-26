class_name Aguante
extends RefCounted
## Regla del sprint y de los castañazos: se gasta poco a poco al esprintar y de golpe con cada castañazo, y si no, se recupera. Si se
## gasta del todo, durante un rato no se puede esprintar aunque se esté recuperando. No sabe nada de teclas ni de nodos.

var _ajustes: AjustesJugador
var _queda := 1.0
var _descanso := 0.0
var _esprintando := false


func _init(ajustes: AjustesJugador) -> void:
	_ajustes = ajustes


## De 0, vacío, a 1, lleno.
func queda() -> float:
	return _queda


func esprintando() -> bool:
	return _esprintando


func cansado() -> bool:
	return _descanso > 0.0


func avanzar(delta: float, quiere_esprintar: bool) -> void:
	_descanso = maxf(_descanso - delta, 0.0)
	_esprintando = quiere_esprintar and not cansado()
	var gasto := delta / _ajustes.sprint_duracion
	if not _esprintando:
		_queda = minf(_queda + gasto / _ajustes.sprint_lentitud_al_recuperar, 1.0)
		return
	gastar(gasto)


## De golpe, en partes del círculo: 1 es entero. Si no queda tanto, se gasta lo que haya.
func gastar(cuanto: float) -> void:
	_queda = maxf(_queda - cuanto, 0.0)
	if is_zero_approx(_queda):
		_esprintando = false
		_descanso = _ajustes.sprint_cansancio
