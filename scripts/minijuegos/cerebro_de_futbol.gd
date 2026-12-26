class_name CerebroDeFutbol
extends Cerebro
## Va a por el balón el que antes llega de su equipo; de los demás, uno se queda cubriendo la portería y el resto sube a esperar el rechace.

enum Papel { BALON, DEFENSA, APOYO }

## Desde más cerca que esto tira a puerta con todo.
const TIRO := 9.5
## Si una persona de su equipo ya está así de cerca del balón, se lo deja.
const ES_SUYO := 1.8
## Lo que apunta como mucho hacia un palo, desde el centro de la portería.
const AL_PALO := 1.0
## Con un rival así de cerca del balón y por delante, no la conduce: la saca de ahí.
const LE_APRIETAN := 2.0

var _juego: Futbol
var _papel := Papel.APOYO
var _palo := 0.0
var _sacarla := false


func _init(yo: Concursante, nivel: AjustesNpc, juego: Futbol) -> void:
	super(yo, nivel)
	_juego = juego


func _pensar() -> void:
	var balon := _plano(_juego.pelota.global_position)
	var companeros := _juego.concursantes.filter(func(c: Concursante) -> bool: return not c.es_rival(_yo))
	companeros.sort_custom(func(a: Concursante, b: Concursante) -> bool: return _hasta(a, balon) < _hasta(b, balon))
	var npcs := companeros.filter(func(c: Concursante) -> bool: return c.cerebro != null)
	var se_lo_deja := companeros.any(func(c: Concursante) -> bool: return c.cerebro == null and _hasta(c, balon) < ES_SUYO)
	if npcs[0] == _yo and not se_lo_deja:
		_papel = Papel.BALON
	else:
		npcs.erase(npcs[0] if not se_lo_deja else null)
		npcs.sort_custom(func(a: Concursante, b: Concursante) -> bool: return _hasta(a, _propia()) < _hasta(b, _propia()))
		# Solo uno y con compañía: defiende si el balón está en su campo.
		var cubre: bool = npcs[0] == _yo and (npcs.size() > 1 or balon.distance_to(_propia()) < balon.distance_to(_rival()))
		_papel = Papel.DEFENSA if cubre else Papel.APOYO
	_sacarla = _aprietan(balon)


func _actuar(delta: float) -> void:
	var balon := _plano(_juego.pelota.global_position)
	var velocidad := _plano(_juego.pelota.linear_velocity)
	match _papel:
		Papel.BALON:
			var a_puerta := balon.distance_to(_rival()) < TIRO
			var meta := _rival() + Vector2(0.0, _palo)
			if _patear_hacia(balon, velocidad, meta, a_puerta or _sacarla, delta):
				_palo = randf_range(-AL_PALO, AL_PALO)
		Papel.DEFENSA:
			var salida := (balon - _propia()).limit_length(6.0) * 0.55
			_ir(_propia() + salida, _aqui().distance_to(_propia() + salida) > 3.0)
		Papel.APOYO:
			var delante := balon.lerp(_rival(), 0.35)
			# Por la banda contraria al balón, para no estorbar.
			delante.y = clampf(-signf(balon.y) * 2.6, -4.5, 4.5)
			_ir(delante, _aqui().distance_to(delante) > 5.0)
	if _papel != Papel.BALON:
		_separarse(_juego.concursantes)


func _aprietan(balon: Vector2) -> bool:
	return _juego.concursantes.any(func(c: Concursante) -> bool:
		return c.es_rival(_yo) and _hasta(c, balon) < LE_APRIETAN and (_plano(c.sitio()) - balon).dot(_rival() - balon) > 0.0)


func _hasta(quien: Concursante, donde: Vector2) -> float:
	return _plano(quien.sitio()).distance_to(donde)


func _propia() -> Vector2:
	return _plano(_juego.porteria_de(_yo.datos.bando).global_position)


func _rival() -> Vector2:
	return _plano(_juego.porteria_de(1 - _yo.datos.bando).global_position)
