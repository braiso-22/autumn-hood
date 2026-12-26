extends Node
## Lo alto que suena cada categoría de sonidos: lo aplica y lo guarda para la próxima vez. Está siempre cargado, con el nombre «Volumenes».
## Las categorías, y sus volúmenes de serie, son los buses de audio del proyecto. El general es «Master», por el que pasan los demás.

signal cambiados

const ARCHIVO := "user://sonido.cfg"
const SECCION := "volumenes"

var _de_serie: Dictionary[StringName, float] = {}


func _ready() -> void:
	for i in AudioServer.bus_count:
		_de_serie[AudioServer.get_bus_name(i)] = AudioServer.get_bus_volume_linear(i)
	_leer()


## De 0, que no se oye, a 1.
func de(categoria: StringName) -> float:
	return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(categoria))


func cambiar(categoria: StringName, volumen: float) -> void:
	_aplicar(categoria, volumen)
	_guardar()
	cambiados.emit()


func restaurar() -> void:
	for categoria in _de_serie:
		_aplicar(categoria, _de_serie[categoria])
	_guardar()
	cambiados.emit()


func _aplicar(categoria: StringName, volumen: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(categoria), clampf(volumen, 0.0, 1.0))


func _guardar() -> void:
	var archivo := ConfigFile.new()
	for categoria in _de_serie:
		archivo.set_value(SECCION, categoria, de(categoria))
	var error := archivo.save(ARCHIVO)
	if error != OK:
		push_warning("No se ha podido guardar el sonido: %s" % error_string(error))


## Lo que falte o no se entienda se queda como de serie.
func _leer() -> void:
	var archivo := ConfigFile.new()
	if archivo.load(ARCHIVO) != OK:
		return
	for categoria in _de_serie:
		if not archivo.has_section_key(SECCION, categoria):
			continue
		var guardado: Variant = archivo.get_value(SECCION, categoria)
		if guardado is float and is_finite(guardado):
			_aplicar(categoria, guardado)
