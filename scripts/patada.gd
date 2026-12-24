class_name Patada
extends Area3D
## Patada del personaje. Golpea lo más cercano que tenga delante cuando llega el pie, no al empezar.
## Solo conoce lo golpeable: cada cosa decide cómo reacciona.

## La fuerza va de 0, parado, a 1, esprintando.
signal acertada(fuerza: float)
signal fallada

@export var ajustes: AjustesPatada

var _fuerza := 0.0
var _tiempo := 0.0
var _dando := false
var _por_llegar := false


func _physics_process(delta: float) -> void:
	if not _dando:
		return
	_tiempo += delta
	if _por_llegar and _tiempo >= ajustes.duracion * ajustes.momento_del_golpe:
		_por_llegar = false
		_llegar()
	if _tiempo >= ajustes.duracion:
		_dando = false


## Hasta que no termina una patada no empieza otra.
func dar(fuerza: float) -> void:
	if _dando:
		return
	_fuerza = clampf(fuerza, 0.0, 1.0)
	_tiempo = 0.0
	_dando = true
	_por_llegar = true


## La corta a medias, sin llegar a dar.
func cancelar() -> void:
	_dando = false


func dando() -> bool:
	return _dando


func _llegar() -> void:
	var objetivo := _mas_cercano()
	if objetivo == null:
		fallada.emit()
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


## Null si no hay nada delante.
func _mas_cercano() -> Golpeable:
	var elegido: Golpeable = null
	for area in get_overlapping_areas():
		var candidato := area as Golpeable
		if candidato and (elegido == null or _distancia(candidato) < _distancia(elegido)):
			elegido = candidato
	return elegido


func _distancia(objetivo: Golpeable) -> float:
	return global_position.distance_squared_to(objetivo.global_position)
