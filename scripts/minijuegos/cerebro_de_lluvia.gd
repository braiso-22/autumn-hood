class_name CerebroDeLluvia
extends Cerebro
## Mira dónde caen las bombas y se va al sitio seguro que tenga más a mano. Mientras no haya peligro, pasea y molesta a quien tenga al lado.

const AL_LADO := 1.0
## Lo que se aparta de más del borde de la explosión.
const HOLGURA_DE_LA_BOMBA := 0.7
## Los sitios que mira alrededor: a cuántos metros y en cuántas direcciones.
const VUELTAS: Array[float] = [1.2, 2.4, 3.8]
const DIRECCIONES := 12

var _juego: Lluvia
var _peligro := false
var _donde := Vector2.ZERO
var _paseo := Vector2.ZERO
var _patada_a: Concursante


func _init(yo: Concursante, nivel: AjustesNpc, juego: Lluvia) -> void:
	super(yo, nivel)
	_juego = juego


func _pensar() -> void:
	var bombas := _juego.bombas().filter(func(b: ProyectilConDueno) -> bool: return b.viva() and _hace_caso(b, _nivel.ve_caer))
	_peligro = _riesgo(_aqui(), bombas) > 0.0
	_patada_a = null
	if _peligro:
		_donde = _el_mejor_sitio(bombas)
		return
	for otro in _juego.concursantes:
		var cerca := _aqui().distance_to(_plano(otro.sitio())) < AL_LADO
		if cerca and otro.es_rival(_yo) and not otro.fuera() and not otro.jugador.aguante.cansado() and randf() < _nivel.malas_pulgas:
			_patada_a = otro
	if _aqui().distance_to(_paseo) < 0.6 or _riesgo(_paseo, bombas) > 0.0:
		_paseo = Vector2.RIGHT.rotated(randf() * TAU) * sqrt(randf()) * _juego.claro * 0.7


func _actuar(_delta: float) -> void:
	if _peligro:
		_ir(_donde, true)
		return
	if _patada_a and _para_patear <= 0.0:
		_patear(false)
		_patada_a = null
		return
	_ir(_paseo, false)
	_manejo.hacia *= 0.6
	_separarse(_juego.concursantes)


## Lo metido que está en alguna explosión, de 0 a 1 por cada una.
func _riesgo(punto: Vector2, bombas: Array) -> float:
	var total := 0.0
	for bomba: ProyectilConDueno in bombas:
		var alcance := bomba.radio() + HOLGURA_DE_LA_BOMBA
		total += maxf(1.0 - punto.distance_to(_plano(bomba.cae_en())) / alcance, 0.0)
	return total


## Lo primero, que no le dé; luego, que esté cerca y hacia el centro.
func _el_mejor_sitio(bombas: Array) -> Vector2:
	var mejor := _aqui()
	var menos := INF
	for lejos in VUELTAS:
		for i in DIRECCIONES:
			var punto := _aqui() + Vector2.RIGHT.rotated(TAU * i / DIRECCIONES) * lejos
			if (punto / _juego.claro).length() > 1.05:
				continue
			var cuesta := _riesgo(punto, bombas) * 20.0 + lejos + (punto / _juego.claro).length()
			if cuesta < menos:
				menos = cuesta
				mejor = punto
	return mejor
