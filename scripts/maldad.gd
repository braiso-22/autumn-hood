class_name Maldad
extends RefCounted
## La cuenta de lo malo que se ha sido, que nunca se enseña. Va con el personaje de una zona a otra, como la mochila.
## No sabe nada de nodos ni de pantallas.

enum Camino { PACIFICO, NEUTRO, MALVADO }

var _ajustes: AjustesMaldad
var _muertes := 0


func _init(ajustes: AjustesMaldad) -> void:
	_ajustes = ajustes


func sumar_muerte() -> void:
	_muertes += 1


func muertes() -> int:
	return _muertes


func camino() -> Camino:
	if _muertes == 0:
		return Camino.PACIFICO
	return Camino.MALVADO if _muertes >= _ajustes.malvado_desde else Camino.NEUTRO
