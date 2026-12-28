class_name MarcadorDeVidas
extends Marcador
## El de los juegos en los que se sobrevive: los puntos de un bando son las vidas que le quedan entre todos los suyos, y gana el último en pie.
## Con un solo bando no hay rival: se acaba cuando cae.

var _vidas: Array[int] = []
var _bando_de: Array[int] = []
## Los bandos que ya no tienen a nadie, en el orden en que han caído.
var _caidos: Array[int] = []


## El bando de cada uno, en orden.
func _init(bandos_que_hay: int, de_quien: Array[int], cada_uno: int) -> void:
	super(bandos_que_hay)
	_bando_de = de_quien
	_vidas.resize(de_quien.size())
	_vidas.fill(cada_uno)
	_sumar_vidas()


func vidas(quien: int) -> int:
	return _vidas[quien]


## Si al quitarles una vida a esos ya no quedaría nadie que ganase. Con un solo bando, nunca.
func empatarian(quienes: Array[int]) -> bool:
	return bandos() > 1 and range(_vidas.size()).all(func(i: int) -> bool: return _vidas[i] - (1 if i in quienes else 0) <= 0)


## Devuelve los que se quedan sin ninguna.
func quitar_vida(quienes: Array[int]) -> Array[int]:
	var sin_vidas: Array[int] = []
	for quien in quienes:
		if _vidas[quien] == 0:
			continue
		_vidas[quien] -= 1
		if _vidas[quien] == 0:
			sin_vidas.append(quien)
	_sumar_vidas()
	for bando in bandos():
		if puntos(bando) == 0 and not bando in _caidos:
			_caidos.append(bando)
	cambiado.emit()
	return sin_vidas


## El único bando en pie, o -1 si aún hay más de uno. Si solo había uno, él cuando ya ha caído.
func gana() -> int:
	if bandos() == 1:
		return 0 if _caidos.size() == 1 else -1
	return range(bandos()).filter(func(b: int) -> bool: return puntos(b) > 0)[0] if _caidos.size() == bandos() - 1 else -1


## Quien más aguantó, antes.
func clasificacion() -> Array[int]:
	var orden: Array[int] = []
	orden.assign(super().filter(func(b: int) -> bool: return puntos(b) > 0))
	var al_reves := _caidos.duplicate()
	al_reves.reverse()
	orden.append_array(al_reves)
	return orden


func _sumar_vidas() -> void:
	_puntos.fill(0)
	for i in _vidas.size():
		_puntos[_bando_de[i]] += _vidas[i]
