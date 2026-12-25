extends Node
## Las teclas con las que se juega: las aplica al juego y las guarda para la próxima vez. Está siempre cargado, con el nombre «Controles».
## Las de serie, y las acciones que hay, son las del proyecto. Los botones del mando también, y esos no se cambian.
## Sabe si se está jugando con teclado o con mando: con lo último que se haya tocado.

## Hay que volver a dibujar las teclas: porque son otras, o porque se ha pasado del teclado al mando o al revés.
signal cambiados
## Se ha desconectado el mando con el que se jugaba.
signal mando_perdido

const ARCHIVO := "user://controles.cfg"
const SECCION := "teclas"
## Las acciones de Godot para moverse por los menús, que no se cambian.
const DE_GODOT := "ui_"
## Va siempre con Escape, que tampoco se cambia.
const PAUSA := &"pausa"
## Lo que hay que mover un stick o un gatillo para dar por hecho que se juega con él. Alguno, suelto, no se queda en el centro.
const SIN_QUERER := 0.5
const SIN_MANDO := -1
## La rueda no está: acerca y aleja siempre, y no se puede mantener pulsada.
const BOTONES: Array[MouseButton] = [
	MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2,
]

var _teclas: Teclas
## El mando con el que se está jugando.
var _mando := SIN_MANDO


func _ready() -> void:
	var de_serie: Dictionary[StringName, InputEvent] = {}
	for accion in InputMap.get_actions():
		if not accion.begins_with(DE_GODOT) and accion != PAUSA:
			de_serie[accion] = _la_primera(accion, false)
	_teclas = Teclas.new(de_serie)
	_leer()
	_aplicar()
	# Antes que nadie, para enterarse también de lo que otros se quedan.
	get_window().window_input.connect(_mirar_con_que_se_juega)
	Input.joy_connection_changed.connect(_al_conectar_o_desconectar)


func con_mando() -> bool:
	return _mando != SIN_MANDO


func boton_de(accion: StringName) -> InputEvent:
	return _la_primera(accion, true)


func tecla_de(accion: StringName) -> InputEvent:
	return _teclas.de(accion)


func repetida(accion: StringName) -> bool:
	return _teclas.repetida(accion)


func cambiar(accion: StringName, tecla: InputEvent) -> void:
	_teclas.poner(accion, tecla)
	_aplicar()
	_guardar()


## Las de serie. Con `salvo`, las que traiga van por encima.
func restaurar(salvo: Dictionary[StringName, InputEvent] = {}) -> void:
	_teclas.restaurar(salvo)
	_aplicar()
	_guardar()


## Lo que se acaba de pulsar, si sirve para una acción, sin lo que sobra: ni mayúsculas a la vez ni dónde estaba el ratón. Si no sirve, null.
func elegida(evento: InputEvent) -> InputEvent:
	if not evento.is_pressed() or evento.is_echo():
		return null
	if evento is InputEventKey:
		var tecla: InputEventKey = evento
		return _tecla(tecla.physical_keycode, tecla.key_label) if tecla.physical_keycode != KEY_NONE else null
	if evento is InputEventMouseButton:
		var boton: InputEventMouseButton = evento
		return _boton(boton.button_index) if boton.button_index in BOTONES else null
	return null


func _aplicar() -> void:
	for accion in _teclas.acciones():
		for evento in InputMap.action_get_events(accion):
			if not _es_de_mando(evento):
				InputMap.action_erase_event(accion, evento)
		InputMap.action_add_event(accion, _teclas.de(accion))
	cambiados.emit()


## Mover el ratón no cuenta, que puede ser sin querer.
func _mirar_con_que_se_juega(evento: InputEvent) -> void:
	var movimiento := evento as InputEventJoypadMotion
	if evento is InputEventJoypadButton or (movimiento and absf(movimiento.axis_value) > SIN_QUERER):
		_jugar_con(evento.device)
	elif evento is InputEventKey or evento is InputEventMouseButton:
		_jugar_con(SIN_MANDO)


func _jugar_con(mando: int) -> void:
	var antes := con_mando()
	_mando = mando
	if con_mando() != antes:
		cambiados.emit()


func _al_conectar_o_desconectar(mando: int, conectado: bool) -> void:
	if not conectado and mando == _mando:
		mando_perdido.emit()


## La primera que tenga una acción, del mando o de las demás.
func _la_primera(accion: StringName, del_mando: bool) -> InputEvent:
	for evento in InputMap.action_get_events(accion):
		if _es_de_mando(evento) == del_mando:
			return evento
	return null


func _es_de_mando(evento: InputEvent) -> bool:
	return evento is InputEventJoypadButton or evento is InputEventJoypadMotion


## Con números y no con el evento entero, porque un archivo con objetos podría traer código dentro.
func _guardar() -> void:
	var archivo := ConfigFile.new()
	for accion in _teclas.acciones():
		var evento := _teclas.de(accion)
		if evento is InputEventKey:
			var tecla: InputEventKey = evento
			archivo.set_value(SECCION, accion, {"tecla": tecla.physical_keycode, "letra": tecla.key_label})
		else:
			archivo.set_value(SECCION, accion, {"boton": (evento as InputEventMouseButton).button_index})
	var error := archivo.save(ARCHIVO)
	if error != OK:
		push_warning("No se han podido guardar los controles: %s" % error_string(error))


## Lo que falte o no se entienda se queda como de serie.
func _leer() -> void:
	var archivo := ConfigFile.new()
	if archivo.load(ARCHIVO) != OK:
		return
	for accion in _teclas.acciones():
		var guardada: Variant = archivo.get_value(SECCION, accion, {})
		if not guardada is Dictionary:
			continue
		var tecla: Variant = guardada.get("tecla", KEY_NONE)
		var letra: Variant = guardada.get("letra", KEY_NONE)
		var boton: Variant = guardada.get("boton", MOUSE_BUTTON_NONE)
		if tecla is int and letra is int and tecla != KEY_NONE:
			_teclas.poner(accion, _tecla(tecla, letra))
		elif boton is int and boton in BOTONES:
			_teclas.poner(accion, _boton(boton))


## Por el sitio que ocupa en el teclado. La letra solo es para dibujarla.
func _tecla(sitio: Key, letra: Key) -> InputEventKey:
	var tecla := InputEventKey.new()
	tecla.device = -1
	tecla.physical_keycode = sitio
	tecla.key_label = letra
	return tecla


func _boton(cual: MouseButton) -> InputEventMouseButton:
	var boton := InputEventMouseButton.new()
	boton.device = -1
	boton.button_index = cual
	return boton
