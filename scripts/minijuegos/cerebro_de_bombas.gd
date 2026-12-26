class_name CerebroDeBombas
extends Cerebro
## Elige a un rival y la bomba que mejor le venga, se pone detrás y se la manda. Se aparta de las que le vienen y de las que van a
## explotar, y al que tiene al lado le puede dar una patada.

## A más distancia que esta no acierta: primero acerca la bomba.
const TIRO := 7.5
const AL_LADO := 1.0
## Lo que mira hacia delante para ver si una bomba le va a dar, en segundos.
const LA_VE_VENIR := 0.7
## Lo lejos que se queda de una que va a explotar.
const LEJOS := 3.0

var _juego: Bombas
var _bomba: BombaConDueno
var _victima: Concursante
var _patada_a: Concursante
## La que ya ha decidido si esquiva o no.
var _vista: BombaConDueno
var _huye := Vector2.ZERO


func _init(yo: Concursante, nivel: AjustesNpc, juego: Bombas) -> void:
	super(yo, nivel)
	_juego = juego


func _pensar() -> void:
	_mirar_si_le_viene_una()
	_mirar_si_explota_una()
	var rivales := _juego.concursantes.filter(func(c: Concursante) -> bool: return c.es_rival(_yo) and not c.a_salvo())
	_patada_a = null
	for rival: Concursante in rivales:
		if _hasta(rival) < AL_LADO and not rival.jugador.aguante.cansado() and randf() < _nivel.malas_pulgas:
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
	if _patada_a and _hasta(_patada_a) < ALCANCE and _para_patear <= 0.0:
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


## De cada bomba decide una sola vez si la esquiva: si no, a fuerza de mirar acabaría esquivándolas todas.
func _mirar_si_le_viene_una() -> void:
	_huye = Vector2.ZERO
	for bomba in _juego.bombas():
		if not bomba.peligrosa_para(_yo):
			continue
		var hacia := _aqui() - _plano(bomba.sitio())
		var velocidad := _plano(bomba.velocidad())
		var rumbo := velocidad.normalized()
		var cerca := hacia.dot(rumbo)
		if cerca < 0.0 or cerca > velocidad.length() * LA_VE_VENIR or absf(hacia.dot(rumbo.orthogonal())) > 0.8:
			continue
		if bomba == _vista:
			continue
		_vista = bomba
		if randf() < _nivel.esquiva:
			var lado := rumbo.orthogonal()
			_huye = lado if hacia.dot(lado) >= 0.0 else -lado
			# Lo que tarda en pasar.
			_para_pensar = 0.35


## Lo mismo con las que van a explotar.
func _mirar_si_explota_una() -> void:
	if not _huye.is_zero_approx():
		return
	for bomba in _juego.bombas():
		var hacia := _aqui() - _plano(bomba.sitio())
		if bomba.a_punto() and hacia.length() < LEJOS and _hace_caso(bomba, _nivel.esquiva):
			_huye = Vector2.RIGHT.rotated(randf() * TAU) if hacia.is_zero_approx() else hacia.normalized()
			return


func _hasta(quien: Concursante) -> float:
	return _aqui().distance_to(_plano(quien.sitio()))
