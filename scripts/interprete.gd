class_name Interprete
extends RefCounted
## Adivina qué se ha preguntado comparándolo con los ejemplos de cada respuesta, sin ningún modelo: parte las palabras en trozos de tres letras
## y busca el ejemplo que más comparte. Los trozos raros pesan más que los que salen en todas partes. Así aguanta las faltas y las otras formas
## de una palabra, pero no los sinónimos: para eso hay que añadir ejemplos.
## Solo entiende la frase. Qué respuestas valen y qué pasa con ellas es cosa de la Conversacion.

const TROZO := 3
const SIN_TILDE: Dictionary[String, String] = {"á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ü": "u"}
const LETRAS := "abcdefghijklmnñopqrstuvwxyz"

## Lo que se ha entendido de una frase.
class Entendido:
	var opciones: Array[Respuesta] = []
	## Es la primera, sin duda. Si no, hay que preguntar cuál.
	var claro := false


var _ajustes: AjustesCharla
## Los ejemplos de cada respuesta, ya partidos y con sus pesos.
var _ejemplos: Dictionary[Respuesta, Array] = {}
## En cuántos ejemplos sale cada trozo, y cuántos ejemplos hay.
var _en_cuantos: Dictionary[String, int] = {}
var _total := 0


func _init(respuestas: Array[Respuesta], ajustes: AjustesCharla) -> void:
	_ajustes = ajustes
	var partidos: Dictionary[Respuesta, Array] = {}
	for respuesta in respuestas:
		partidos[respuesta] = []
		for ejemplo: String in respuesta.ejemplos + PackedStringArray([respuesta.pregunta]):
			var trozos := _partir(ejemplo)
			partidos[respuesta].append(trozos)
			_total += 1
			for trozo in trozos:
				_en_cuantos[trozo] = _en_cuantos.get(trozo, 0) + 1
	for respuesta in partidos:
		_ejemplos[respuesta] = partidos[respuesta].map(_pesar)


## Las que puede haber querido decir, de más a menos parecida. Ninguna si no se parece a nada.
func entender(frase: String, posibles: Array[Respuesta]) -> Entendido:
	var parecidos := comparar(frase, posibles)
	var orden: Array[Respuesta] = parecidos.keys()
	orden.sort_custom(func(a: Respuesta, b: Respuesta) -> bool: return parecidos[a] > parecidos[b])
	orden = orden.filter(func(r: Respuesta) -> bool: return parecidos[r] >= _ajustes.parecido_minimo)
	var entendido := Entendido.new()
	entendido.opciones = orden.slice(0, _ajustes.opciones)
	if not orden.is_empty():
		var primera := parecidos[orden[0]]
		var saca := primera - (parecidos[orden[1]] if orden.size() > 1 else 0.0)
		entendido.claro = primera >= _ajustes.parecido_seguro or (primera >= _ajustes.parecido_claro and saca >= _ajustes.ventaja)
	return entendido


## Lo que se parece la frase a cada una, de 0 a 1.
func comparar(frase: String, posibles: Array[Respuesta]) -> Dictionary[Respuesta, float]:
	var pesos := _pesar(_partir(frase))
	var parecidos: Dictionary[Respuesta, float] = {}
	for respuesta in posibles:
		var mejor := 0.0
		for ejemplo: Dictionary[String, float] in _ejemplos[respuesta]:
			mejor = maxf(mejor, _parecido(pesos, ejemplo))
		parecidos[respuesta] = mejor
	return parecidos


## Cuántas veces sale cada trozo. Las palabras enteras también cuentan, con un signo delante.
func _partir(frase: String) -> Dictionary[String, int]:
	var trozos: Dictionary[String, int] = {}
	for palabra in _limpiar(frase).split(" ", false):
		var entera := "=" + palabra
		trozos[entera] = trozos.get(entera, 0) + 1
		var con_bordes := "_" + palabra + "_"
		for i in con_bordes.length() - TROZO + 1:
			var trozo := con_bordes.substr(i, TROZO)
			trozos[trozo] = trozos.get(trozo, 0) + 1
	return trozos


## Solo letras, en minúscula y sin tildes. La eñe se queda, que es otra letra.
func _limpiar(frase: String) -> String:
	var limpia := ""
	for letra in frase.to_lower():
		letra = SIN_TILDE.get(letra, letra)
		limpia += letra if letra in LETRAS else " "
	return limpia


## Lo que pesa cada trozo, más cuanto más raro. En conjunto miden 1, para que dé igual lo larga que sea la frase.
func _pesar(trozos: Dictionary[String, int]) -> Dictionary[String, float]:
	var pesos: Dictionary[String, float] = {}
	var suma := 0.0
	for trozo in trozos:
		# Los que no salen en ningún ejemplo también cuentan: una frase de otra cosa se parecerá menos.
		var peso := (1.0 + log(trozos[trozo])) * log(1.0 + _total / float(_en_cuantos.get(trozo, 1)))
		pesos[trozo] = peso
		suma += peso * peso
	var largo := sqrt(suma)
	for trozo in pesos:
		pesos[trozo] /= largo
	return pesos


func _parecido(unos: Dictionary[String, float], otros: Dictionary[String, float]) -> float:
	var suma := 0.0
	for trozo in unos:
		suma += unos[trozo] * otros.get(trozo, 0.0)
	return suma
