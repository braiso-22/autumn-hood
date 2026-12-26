class_name Marcador
extends RefCounted
## Los puntos de cada bando y quién va ganando. No sabe nada de nodos ni de qué se juega.

signal cambiado

var _puntos: Array[int] = []


func _init(bandos: int) -> void:
	_puntos.resize(bandos)
	_puntos.fill(0)


func puntos(bando: int) -> int:
	return _puntos[bando]


func bandos() -> int:
	return _puntos.size()


func sumar(bando: int) -> void:
	_puntos[bando] += 1
	cambiado.emit()


## El que va por delante, o -1 si hay empate arriba.
func gana() -> int:
	var mejor: int = _puntos.max()
	return _puntos.find(mejor) if _puntos.count(mejor) == 1 else -1


## Los bandos, de más puntos a menos.
func clasificacion() -> Array[int]:
	var orden: Array[int] = []
	orden.assign(range(_puntos.size()))
	orden.sort_custom(func(a: int, b: int) -> bool: return _puntos[a] > _puntos[b] or (_puntos[a] == _puntos[b] and a < b))
	return orden
