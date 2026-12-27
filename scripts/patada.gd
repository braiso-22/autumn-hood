class_name Patada
extends Area3D
## Patada del personaje. Golpea lo más cercano que tenga delante cuando llega el pie, no al empezar.
## Solo conoce lo golpeable: cada cosa decide cómo reacciona. Los castañazos se encadenan sin esperar a que baje la pierna.

## La fuerza va de 0, parado, a 1, esprintando.
signal acertada(fuerza: float)
signal fallada(fuerza: float)
## A qué le ha dado, justo antes de que reaccione.
signal da(objetivo: Golpeable)
## Un castañazo contra algo que duele.
signal contra_algo_duro
## Un castañazo contra un enemigo o contra algo duro.
signal contra_algo_que_cansa

@export var ajustes: AjustesPatada

## A lo que no le puede dar, como a sí mismo.
var intocables: Array[Golpeable] = []

var _fuerza := 0.0
var _tiempo := 0.0
var _dando := false
var _por_llegar := false
## Lo que lleva echando la pierna atrás, en segundos.
var _carga := 0.0


func _physics_process(delta: float) -> void:
	if not _dando:
		return
	_tiempo += delta
	if _por_llegar and _tiempo >= ajustes.duracion * ajustes.momento_del_golpe:
		_por_llegar = false
		_llegar()
	if _tiempo >= ajustes.duracion:
		_dando = false


## Hasta que no termina una patada no empieza otra, pero a un castañazo le basta con que el pie ya haya llegado.
func puede_dar(fuerza: float) -> bool:
	return not _dando or (ajustes.es_castanazo(fuerza) and not _por_llegar)


## Con la pierna ya atrás no coge impulso, y el pie llega antes.
func dar(fuerza: float, con_la_pierna_atras := false) -> void:
	if not puede_dar(fuerza):
		return
	descargar()
	_fuerza = clampf(fuerza, 0.0, 1.0)
	_tiempo = ajustes.duracion * ajustes.pierna_atras if con_la_pierna_atras else 0.0
	_dando = true
	_por_llegar = true


## Hay que pedirlo en cada paso, mientras se esté cargando.
func cargar(delta: float) -> void:
	if _dando:
		return
	_carga = minf(_carga + delta, ajustes.tiempo_de_carga)


## Baja la pierna sin chutar.
func descargar() -> void:
	_carga = 0.0


## La corta a medias, sin llegar a dar.
func cancelar() -> void:
	_dando = false
	descargar()


func dando() -> bool:
	return _dando


## Ya la está dando, pero el pie aún no ha llegado.
func por_llegar() -> bool:
	return _dando and _por_llegar


func cargando() -> bool:
	return _carga > 0.0


## La pierna ya está atrás del todo.
func cargada() -> bool:
	return _carga >= ajustes.tiempo_de_carga


## Por dónde va, de 0 a 1.
func recorrido() -> float:
	return _tiempo / ajustes.duracion


## Lo que falta para que llegue el pie, en segundos. Si no la está dando, lo que tardaría.
func hasta_el_golpe() -> float:
	return ajustes.duracion * ajustes.momento_del_golpe - (_tiempo if por_llegar() else 0.0)


## En línea recta desde el personaje, sin contar la altura. Se le puede sumar lo que se vaya a mover hasta entonces respecto a él.
func rumbo_hacia(objetivo: Golpeable, se_mueve := Vector3.ZERO) -> Vector3:
	var hacia := objetivo.global_position + se_mueve - global_position
	hacia.y = 0.0
	return global_basis.z if hacia.is_zero_approx() else hacia.normalized()


func _llegar() -> void:
	var objetivo := Golpeable.mas_cercano(self, intocables)
	if objetivo == null:
		fallada.emit(_fuerza)
		return
	var fuerte := ajustes.es_castanazo(_fuerza)
	da.emit(objetivo)
	objetivo.golpear(_impulso_hacia(objetivo), fuerte)
	acertada.emit(_fuerza)
	if fuerte and objetivo.duro:
		contra_algo_duro.emit()
	if fuerte and objetivo.cansa_mas():
		contra_algo_que_cansa.emit()


func _impulso_hacia(objetivo: Golpeable) -> Vector3:
	var adelante := lerpf(ajustes.impulso_parado, ajustes.impulso_esprintando, pow(_fuerza, ajustes.curva))
	return rumbo_hacia(objetivo) * adelante + Vector3.UP * lerpf(ajustes.arriba_parado, ajustes.arriba_esprintando, _fuerza)
