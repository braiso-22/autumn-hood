class_name RecordDeLluvia
extends RefCounted
## Lo máximo que ha aguantado alguien solo en la lluvia de bombas, en segundos y décimas. Hay uno por ordenador y se guarda en disco.

const ARCHIVO := "user://records.cfg"
const SECCION := "lluvia"
const CLAVE := "en_solitario"


## Cero si todavía no hay.
static func mejor() -> float:
	var archivo := ConfigFile.new()
	if archivo.load(ARCHIVO) != OK:
		return 0.0
	var guardado: Variant = archivo.get_value(SECCION, CLAVE, 0.0)
	return maxf(guardado, 0.0) if guardado is float else 0.0


## Lo guarda si es mejor que el que había, y dice si lo es.
static func intentar(segundos: float) -> bool:
	var tiempo := en_decimas(segundos)
	if tiempo <= mejor():
		return false
	var archivo := ConfigFile.new()
	archivo.set_value(SECCION, CLAVE, tiempo)
	var error := archivo.save(ARCHIVO)
	if error != OK:
		push_warning("No se ha podido guardar el récord de la lluvia de bombas: %s" % error_string(error))
	return true


## Sin lo que no se enseña, para que dos tiempos que se ven iguales lo sean.
static func en_decimas(segundos: float) -> float:
	return floorf(segundos * 10.0) / 10.0


static func en_texto(segundos: float) -> String:
	var decimas := roundi(en_decimas(segundos) * 10.0)
	@warning_ignore("integer_division")
	return "%d:%02d,%d" % [decimas / 600, decimas / 10 % 60, decimas % 10]
