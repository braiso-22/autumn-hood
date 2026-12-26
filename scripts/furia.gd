class_name Furia
extends RefCounted
## Regla de la pelea con el castañito gigante: qué está haciendo, cuántos bellotazos lleva y cuándo se acaba.
## Le cuentan lo que pasa y él decide. No sabe nada de nodos, de choques ni de animaciones.

signal cambiado(estado: Estado)
## Da el golpe en el suelo que hace caer las bellotas.
signal golpea
## Ha tirado al personaje más veces de las que aguanta.
signal vence

enum Estado { CAYENDO, GOLPEANDO, EMBISTIENDO, RIENDO, SALTANDO, HUYENDO, PANZA_ARRIBA, MUERTO }

var _ajustes: AjustesGigante
var _estado := Estado.CAYENDO
## Lo que falta para el siguiente ataque.
var _queda := 0.0
var _toca_embestir := false
var _bellotazos := 0
var _ronda := 1
var _caidas := 0
## Lo que le queda de risa, y si después tiene que irse a uno de sus sitios.
var _risa := 0.0
var _despues_salta := false


func _init(ajustes: AjustesGigante) -> void:
	_ajustes = ajustes


func estado() -> Estado:
	return _estado


func ronda() -> int:
	return _ronda


func ultima_ronda() -> bool:
	return _ronda == _ajustes.rondas


## Lo rápido que va: 1 es lo normal. Con la pelea acabada vuelve a lo normal.
func prisa() -> float:
	if not ultima_ronda() or _estado in [Estado.HUYENDO, Estado.PANZA_ARRIBA, Estado.MUERTO]:
		return 1.0
	return _ajustes.prisa_al_final


## Los bellotazos que le faltan para acabar la pelea.
func vidas() -> int:
	if _estado in [Estado.HUYENDO, Estado.PANZA_ARRIBA, Estado.MUERTO]:
		return 0
	return (_ajustes.rondas - _ronda + 1) * _ajustes.bellotazos_por_ronda - _bellotazos


## Las caídas que le quedan al personaje. Cero si en esta pelea no se pierde.
func vidas_del_personaje() -> int:
	return maxi(_ajustes.caidas_que_aguanta_el_jugador - _caidas, 0)


## Lo que se le ve venir el siguiente ataque: 0 si aún no, y 1 justo cuando ataca.
func amenaza() -> float:
	if _estado != Estado.GOLPEANDO:
		return 0.0
	return clampf(1.0 - _queda / _ajustes.aviso, 0.0, 1.0)


## El siguiente ataque es una embestida, y no un golpe en el suelo.
func va_a_embestir() -> bool:
	return _toca_embestir


func avanzar(delta: float) -> void:
	if _estado == Estado.RIENDO:
		_risa -= delta
		if _risa <= 0.0:
			_pasar_a(Estado.SALTANDO if _despues_salta else Estado.GOLPEANDO)
		return
	if _estado != Estado.GOLPEANDO:
		return
	_queda = maxf(_queda - delta * prisa(), 0.0)
	if not is_zero_approx(_queda):
		return
	if _toca_embestir:
		_toca_embestir = false
		_pasar_a(Estado.EMBISTIENDO)
	else:
		_toca_embestir = _ajustes.embiste
		_queda = _ajustes.ritmo
		golpea.emit()


## Ha llegado al suelo, del cielo o de un salto.
func aterrizar() -> void:
	if _estado in [Estado.CAYENDO, Estado.SALTANDO]:
		_toca_embestir = false
		_queda = _ajustes.al_aterrizar
		_pasar_a(Estado.GOLPEANDO)


## La embestida se acaba, porque ha frenado, ha chocado o ha dado a alguien. Vuelve de un salto a uno de sus sitios:
## si se quedara pegado al personaje en un rincón, lo tiraría una y otra vez.
func parar() -> void:
	if _estado == Estado.EMBISTIENDO:
		_pasar_a(Estado.SALTANDO)


## Ha tirado al personaje. Se ríe un rato y luego sigue con lo que estaba; si lo ha tirado embistiendo, vuelve a uno de sus sitios.
## Con la pelea ya ganada por el personaje no cuenta. Devuelve si ha contado.
func tirar_al_personaje() -> bool:
	if _ha_ganado() or _estado in [Estado.HUYENDO, Estado.PANZA_ARRIBA, Estado.MUERTO]:
		return false
	_caidas += 1
	if _estado in [Estado.GOLPEANDO, Estado.EMBISTIENDO]:
		_despues_salta = _estado == Estado.EMBISTIENDO
		_risa = _ajustes.risa
		_pasar_a(Estado.RIENDO)
	if _ha_ganado():
		vence.emit()
	return true


## Si le ha dolido. En el aire o panza arriba, no. Tampoco si ya ha ganado él.
func recibir_bellotazo() -> bool:
	if _ha_ganado() or not _estado in [Estado.GOLPEANDO, Estado.EMBISTIENDO, Estado.RIENDO]:
		return false
	_bellotazos += 1
	if _bellotazos < _ajustes.bellotazos_por_ronda:
		return true
	_bellotazos = 0
	if _ronda < _ajustes.rondas:
		_ronda += 1
		_pasar_a(Estado.SALTANDO)
	else:
		_pasar_a(Estado.PANZA_ARRIBA if _ajustes.hay_que_matarlo else Estado.HUYENDO)
	return true


## Solo lo mata panza arriba.
func recibir_bombazo() -> void:
	if _estado == Estado.PANZA_ARRIBA:
		_pasar_a(Estado.MUERTO)


func _ha_ganado() -> bool:
	return _ajustes.caidas_que_aguanta_el_jugador > 0 and _caidas >= _ajustes.caidas_que_aguanta_el_jugador


func _pasar_a(nuevo: Estado) -> void:
	_estado = nuevo
	cambiado.emit(nuevo)
