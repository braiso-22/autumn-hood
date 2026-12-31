class_name CerebroDeHielo
extends Cerebro
## Si hay un rival congelado a mano, lo lleva hacia el agua que tenga más cerca. Si no, busca una bola de nieve y se la manda a alguien. Antes que nada
## mira dónde pisa: frena al llegar al borde y se va de lo que se está agrietando, si se ha dado cuenta.

const TIRO := 7.0
const AL_LADO := 1.0
## Hasta dónde va a por un congelado.
const A_POR_EL := 6.0
## Con el agua más lejos que esto, le da un castañazo.
const LEJOS_DEL_AGUA := 2.4
## Lo que tarda en frenar, en segundos: mira si por entonces seguirá en el hielo.
const FRENAZO := 0.42

var _juego: Hielo
var _bola: ProyectilConDueno
var _victima: Concursante
var _congelado: Concursante
var _agua := Vector2.ZERO
var _patada_a: Concursante
var _huye := Vector2.ZERO
var _refugio := Vector2.ZERO


func _init(yo: Concursante, nivel: AjustesNpc, juego: Hielo) -> void:
	super(yo, nivel)
	_juego = juego


func _pensar() -> void:
	_huye = _esquivar(_juego.bolas())
	_refugio = _donde_mas_seguro()
	_elegir_congelado()
	_patada_a = null
	var rivales := _juego.concursantes.filter(func(c: Concursante) -> bool: return c.es_rival(_yo) and not c.a_salvo() and not c.fuera())
	for rival: Concursante in rivales:
		if _hasta_el(rival) < AL_LADO and not rival.jugador.aguante.cansado() and randf() < _nivel.malas_pulgas:
			_patada_a = rival
	_elegir_bola(rivales)


func _actuar(delta: float) -> void:
	if _yo.jugador.congelado():
		parar()
		if randf() < _nivel.forcejeo * delta:
			_yo.jugador.patear()
		return
	if not _firme(_aqui()):
		_ir(_refugio, true)
		return
	if not _huye.is_zero_approx():
		_ir(_aqui() + _huye * 2.0, true)
	elif _congelado and _congelado.jugador.congelado() and not _congelado.fuera():
		_patear_hacia(_plano(_congelado.sitio()), _plano(_congelado.jugador.velocity), _agua, _plano(_congelado.sitio()).distance_to(_agua) > LEJOS_DEL_AGUA, delta)
	elif _patada_a and _hasta_el(_patada_a) < ALCANCE and _para_patear <= 0.0:
		_patear(false)
		_patada_a = null
	elif is_instance_valid(_bola) and _victima and _bola.lista():
		var bola := _plano(_bola.sitio())
		var rival := _plano(_victima.sitio())
		_patear_hacia(bola, _plano(_bola.velocidad()), rival + _plano(_victima.jugador.velocity) * bola.distance_to(rival) / 9.0, false, delta)
		_separarse(_juego.concursantes)
	else:
		_ir(_refugio, false)
		_separarse(_juego.concursantes)
	_no_caerse()


func _elegir_congelado() -> void:
	_congelado = null
	var mejor := A_POR_EL
	for otro in _juego.concursantes:
		if otro.es_rival(_yo) and otro.jugador.congelado() and not otro.fuera() and _hasta_el(otro) < mejor:
			mejor = _hasta_el(otro)
			_congelado = otro
	if _congelado:
		_agua = _juego.pista.agua_mas_cercana(_plano(_congelado.sitio()))


func _elegir_bola(rivales: Array) -> void:
	_bola = null
	_victima = null
	var mejor := INF
	for bola in _juego.bolas():
		var donde := _plano(bola.sitio())
		if not bola.lista() or not _firme(donde):
			continue
		for rival: Concursante in rivales:
			var tiro := donde.distance_to(_plano(rival.sitio()))
			var cuesta := _aqui().distance_to(donde) + tiro * 0.6 + (4.0 if tiro > TIRO else 0.0)
			if cuesta < mejor:
				mejor = cuesta
				_bola = bola
				_victima = rival


## Una placa entera, cerca y hacia dentro.
func _donde_mas_seguro() -> Vector2:
	var mejor := Vector2.ZERO
	var menos := INF
	for placa in _juego.pista.enteras():
		var cuesta := _aqui().distance_to(placa.centro) + (placa.centro / _juego.pista.medidas).length() * 5.0
		if cuesta < menos:
			menos = cuesta
			mejor = placa.centro
	return mejor


## Hay hielo y, que él sepa, no se está agrietando.
func _firme(punto: Vector2) -> bool:
	var placa := _juego.pista.placa_en(punto)
	return placa != null and (placa.estado == Placa.Estado.ENTERA or not _hace_caso(placa, _nivel.ve_caer))


## Si por donde va se acaba el hielo, da media vuelta. De lo que mira por delante, lo que le da tiempo a frenar.
func _no_caerse() -> void:
	var va := _plano(_yo.jugador.velocity)
	if _firme(_aqui() + va * FRENAZO + _manejo.hacia * 0.35):
		return
	_manejo.corre = false
	_manejo.hacia = (_refugio - _aqui()).normalized()
