class_name Patada
extends Area3D
## Patada del personaje. Golpea lo más cercano que tenga delante cuando llega el pie, no al empezar.
## Solo conoce lo golpeable: cada cosa decide cómo reacciona. También se puede cargar, y entonces sale con toda la fuerza.

## La fuerza va de 0, parado, a 1, esprintando.
signal acertada(fuerza: float)
signal fallada(fuerza: float)

@export var ajustes: AjustesPatada

var _fuerza := 0.0
var _tiempo := 0.0
var _dando := false
var _por_llegar := false
## Lo que lleva cargado, en segundos.
var _carga := 0.0
## Han chutado antes de que la pierna llegara atrás: sale en cuanto llegue.
var _pendiente := false


func _physics_process(delta: float) -> void:
	if not _dando:
		return
	_tiempo += delta
	if _por_llegar and _tiempo >= ajustes.duracion * ajustes.momento_del_golpe:
		_por_llegar = false
		_llegar()
	if _tiempo >= ajustes.duracion:
		_dando = false


## Hasta que no termina una patada no empieza otra. Cargando no cuenta la fuerza que se pida: sale con toda, en cuanto la pierna esté atrás.
func dar(fuerza: float) -> void:
	if _dando:
		return
	if not cargando():
		_empezar(fuerza, 0.0)
	elif cargada():
		_empezar(1.0, ajustes.pierna_atras)
	else:
		_pendiente = true


## Hay que pedirlo en cada paso, mientras se esté cargando.
func cargar(delta: float) -> void:
	if _dando:
		return
	_carga = minf(_carga + delta, ajustes.tiempo_de_carga)
	if _pendiente and cargada():
		_empezar(1.0, ajustes.pierna_atras)


## Baja la pierna sin chutar.
func descargar() -> void:
	_carga = 0.0
	_pendiente = false


## La corta a medias, sin llegar a dar.
func cancelar() -> void:
	_dando = false
	descargar()


func dando() -> bool:
	return _dando


func cargando() -> bool:
	return _carga > 0.0


func cargada() -> bool:
	return _carga >= ajustes.tiempo_de_carga


## Ya han chutado, pero la pierna aún no ha llegado atrás.
func pendiente() -> bool:
	return _pendiente


## Por dónde va, de 0 a 1.
func recorrido() -> float:
	return _tiempo / ajustes.duracion


func _empezar(fuerza: float, desde: float) -> void:
	descargar()
	_fuerza = clampf(fuerza, 0.0, 1.0)
	_tiempo = ajustes.duracion * desde
	_dando = true
	_por_llegar = true


func _llegar() -> void:
	var objetivo := _mas_cercano()
	if objetivo == null:
		fallada.emit(_fuerza)
		return
	objetivo.golpear(_impulso_hacia(objetivo), ajustes.es_castanazo(_fuerza))
	acertada.emit(_fuerza)


## En línea recta desde el personaje, sin contar la altura.
func _impulso_hacia(objetivo: Golpeable) -> Vector3:
	var hacia := objetivo.global_position - global_position
	hacia.y = 0.0
	var rumbo := global_basis.z if hacia.is_zero_approx() else hacia.normalized()
	var adelante := lerpf(ajustes.impulso_parado, ajustes.impulso_esprintando, pow(_fuerza, ajustes.curva))
	return rumbo * adelante + Vector3.UP * lerpf(ajustes.arriba_parado, ajustes.arriba_esprintando, _fuerza)


## Lo que es de fondo, solo si no hay nada más. Null si no hay nada delante.
func _mas_cercano() -> Golpeable:
	var elegido: Golpeable = null
	for area in get_overlapping_areas():
		var candidato := area as Golpeable
		if candidato and (elegido == null or _va_antes(candidato, elegido)):
			elegido = candidato
	return elegido


func _va_antes(uno: Golpeable, otro: Golpeable) -> bool:
	if uno.de_fondo != otro.de_fondo:
		return otro.de_fondo
	return _distancia(uno) < _distancia(otro)


func _distancia(objetivo: Golpeable) -> float:
	return global_position.distance_squared_to(objetivo.global_position)
