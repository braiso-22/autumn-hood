class_name Instinto
extends RefCounted
## Regla de un bicho que avisa y embiste: qué está haciendo y cuándo cambia. Le cuentan lo que pasa y él decide.
## No sabe nada de nodos, de choques ni de animaciones.

signal cambiado(estado: Estado)
## Se le escapan gotas de resina: una por cada parry, otra la primera vez que se estampa y otra al morir.
signal suelta(gotas: int)

enum Estado { PASEANDO, AVISANDO, EMBISTIENDO, LANZADO, VOLCADO, MUERTO }

var _ajustes: AjustesBicho
var _estado := Estado.PASEANDO
## Lo que le queda de aviso, lanzado o volcado.
var _queda := 0.0
var _descanso := 0.0
## Lo que ha encajado, contado en patadas normales.
var _encajado := 0
var _se_ha_estampado := false
## Le han pegado alguna vez. No se le pasa.
var _enfadado := false


func _init(ajustes: AjustesBicho) -> void:
	_ajustes = ajustes


func estado() -> Estado:
	return _estado


func enfadado() -> bool:
	return _enfadado


## Lo que falta para que se le pase lo que está haciendo. Paseando o embistiendo es cero, porque no tienen hora.
func le_queda() -> float:
	return _queda


## La última parte del aviso: coge impulso y ya sale.
func cogiendo_impulso() -> bool:
	return _estado == Estado.AVISANDO and _queda <= _ajustes.ultima_sacudida


## Recuperándose: ni pasea ni hace caso a nadie.
func descansando() -> bool:
	return _estado == Estado.PASEANDO and _descanso > 0.0


func avanzar(delta: float, ve_al_jugador: bool) -> void:
	_queda = maxf(_queda - delta, 0.0)
	match _estado:
		Estado.PASEANDO:
			_descanso = maxf(_descanso - delta, 0.0)
			if ve_al_jugador and not descansando():
				_pasar_a(Estado.AVISANDO, _ajustes.aviso)
		Estado.AVISANDO:
			if not ve_al_jugador:
				_pasar_a(Estado.PASEANDO)
			elif is_zero_approx(_queda):
				_pasar_a(Estado.EMBISTIENDO)
		Estado.LANZADO, Estado.VOLCADO:
			if is_zero_approx(_queda):
				_recuperarse()


## Se ha estampado en plena embestida.
func chocar() -> void:
	if _estado != Estado.EMBISTIENDO:
		return
	_pasar_a(Estado.VOLCADO, _ajustes.volcado)
	if not _se_ha_estampado:
		_se_ha_estampado = true
		suelta.emit(1)


## La embestida se acaba, porque ha frenado o porque ha dado a alguien.
func parar() -> void:
	if _estado == Estado.EMBISTIENDO:
		_recuperarse()


## Solo lo remata una patada fuerte. Las normales lo debilitan, y en plena embestida, cualquiera debilita como una fuerte.
## Panza arriba, una fuerte lo mata siempre, y las demás vuelven a empezar la cuenta.
func recibir_patada(fuerte: bool) -> void:
	if _estado == Estado.MUERTO:
		return
	_enfadado = true
	var parry := _estado == Estado.EMBISTIENDO
	_encajado += _ajustes.patadas_por_castanazo if fuerte or parry else 1
	var debil := _estado == Estado.VOLCADO or _encajado >= _ajustes.castanazos * _ajustes.patadas_por_castanazo
	if fuerte and debil:
		_pasar_a(Estado.MUERTO)
		suelta.emit(2 if parry else 1)
		return
	match _estado:
		Estado.EMBISTIENDO:
			_pasar_a(Estado.VOLCADO, _ajustes.volcado)
		Estado.PASEANDO, Estado.AVISANDO, Estado.LANZADO:
			_pasar_a(Estado.LANZADO, _ajustes.lanzado)
		Estado.VOLCADO:
			_queda = _ajustes.volcado
	if parry:
		suelta.emit(1)


func _recuperarse() -> void:
	_descanso = _ajustes.descanso
	_pasar_a(Estado.PASEANDO)


func _pasar_a(nuevo: Estado, segundos := 0.0) -> void:
	_estado = nuevo
	_queda = segundos
	cambiado.emit(nuevo)
