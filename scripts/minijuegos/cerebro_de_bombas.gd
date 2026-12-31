class_name CerebroDeBombas
extends Cerebro
## Elige a un rival y la bomba que mejor le venga, se pone detrás y se la manda. Se aparta de las que le vienen y de las que van a
## explotar, y al que tiene al lado le puede dar una patada.

## A más distancia que esta no acierta: primero acerca la bomba.
const TIRO := 7.5
const AL_LADO := 1.0
## Lo lejos que se queda de una que va a explotar.
const LEJOS := 3.0

var _juego: Bombas
var _bomba: ProyectilConDueno
var _victima: Concursante
var _patada_a: Concursante
var _huye := Vector2.ZERO


func _init(yo: Concursante, nivel: AjustesNpc, juego: Bombas) -> void:
	super(yo, nivel)
	_juego = juego


func _pensar() -> void:
	_huye = _esquivar(_juego.bombas())
	_mirar_si_explota_una()
	var rivales := _juego.concursantes.filter(func(c: Concursante) -> bool: return c.es_rival(_yo) and not c.a_salvo())
	_patada_a = null
	for rival: Concursante in rivales:
		if _hasta_el(rival) < AL_LADO and not rival.jugador.aguante.cansado() and randf() < _nivel.malas_pulgas:
			_patada_a = rival
	_bomba = null
	_victima = null
	var mejor := INF
	for bomba in _juego.bombas():
		if not bomba.lista() or bomba.a_punto() and _hace_caso(bomba, _nivel.esquiva):
			continue
		var donde := _plano(bomba.sitio())
		for rival: Concursante in rivales:
			# Los cansados se escapan peor, así que van antes.
			var cuesta := _aqui().distance_to(donde) + donde.distance_to(_plano(rival.sitio())) * 0.6
			cuesta -= 2.0 if rival.jugador.aguante.cansado() else 0.0
			if cuesta < mejor:
				mejor = cuesta
				_bomba = bomba
				_victima = rival


func _actuar(delta: float) -> void:
	if not _huye.is_zero_approx():
		_ir(_aqui() + _huye * 2.0, true)
		return
	if _patada_a and _hasta_el(_patada_a) < ALCANCE and _para_patear <= 0.0:
		_patear(false)
		_patada_a = null
		return
	if is_instance_valid(_bomba) and _victima and _bomba.lista():
		var bomba := _plano(_bomba.sitio())
		var rival := _plano(_victima.sitio())
		var a_tiro := bomba.distance_to(rival) < TIRO
		var velocidad := _plano(_victima.jugador.velocity)
		var meta := rival + velocidad * bomba.distance_to(rival) / 15.0
		_patear_hacia(bomba, _plano(_bomba.velocidad()), meta, a_tiro, delta)
	else:
		# Sin bombas, hacia el centro, que es donde más caen.
		_ir(_aqui() * 0.4, false)
	_separarse(_juego.concursantes)


## Una sola vez por bomba, como con las que le vienen.
func _mirar_si_explota_una() -> void:
	if not _huye.is_zero_approx():
		return
	for bomba in _juego.bombas():
		var hacia := _aqui() - _plano(bomba.sitio())
		if bomba.a_punto() and hacia.length() < LEJOS and _hace_caso(bomba, _nivel.esquiva):
			_huye = Vector2.RIGHT.rotated(randf() * TAU) if hacia.is_zero_approx() else hacia.normalized()
			return
