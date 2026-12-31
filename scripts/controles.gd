extends Node
## Las teclas y los botones del mando con los que se juega: los aplica al juego y los guarda para la próxima vez. Está siempre cargado, con el
## nombre «Controles». Los de serie, y las acciones que hay, son los del proyecto. Con el mando, andar va siempre con el stick y la cruceta.
## Sabe si se está jugando con teclado o con mando: con lo último que se haya tocado.

## Hay que volver a dibujar las teclas: porque son otras, o porque se ha pasado del teclado al mando o al revés.
signal cambiados
## Se ha desconectado el mando con el que se jugaba.
signal mando_perdido

const ARCHIVO := "user://controles.cfg"
const SECCION := "teclas"
const SECCION_DEL_MANDO := "botones"
## Las acciones de Godot para moverse por los menús, que no se cambian.
const DE_GODOT := "ui_"
## Va siempre con Escape y con Start, que tampoco se cambian.
const PAUSA := &"pausa"
## Lo que hay que mover un stick o un gatillo para dar por hecho que se juega con él. Alguno, suelto, no se queda en el centro.
const SIN_QUERER := 0.5
const SIN_MANDO := -1
## La rueda no está: acerca y aleja siempre, y no se puede mantener pulsada.
const BOTONES: Array[MouseButton] = [
	MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2,
]
## Los que se pueden poner a una acción: el rombo y los de atrás. Con ellos valen también los gatillos y el stick derecho.
const BOTONES_DEL_MANDO: Array[JoyButton] = [
	JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER,
]
const EJES_DEL_MANDO: Array[JoyAxis] = [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]

var _teclas: Teclas
## Los del mando.
var _botones: Teclas
## El mando con el que se está jugando.
var _mando := SIN_MANDO


func _ready() -> void:
	var teclas: Dictionary[StringName, InputEvent] = {}
	var botones: Dictionary[StringName, InputEvent] = {}
	for accion in InputMap.get_actions():
		if accion.begins_with(DE_GODOT) or accion == PAUSA:
			continue
		teclas[accion] = _la_primera(accion, false)
		# Las de andar llevan primero el stick, así que se quedan fuera.
		var boton := _la_primera(accion, true)
		if boton is InputEventJoypadButton:
			botones[accion] = boton
	_teclas = Teclas.new(teclas)
	_botones = Teclas.new(botones)
	_leer()
	_aplicar()
	# Antes que nadie, para enterarse también de lo que otros se quedan.
	get_window().window_input.connect(_mirar_con_que_se_juega)
	Input.joy_connection_changed.connect(_al_conectar_o_desconectar)


func con_mando() -> bool:
	return _mando != SIN_MANDO


## Con cuál se está jugando, o SIN_MANDO.
func mando() -> int:
	return _mando


func boton_de(accion: StringName) -> InputEvent:
	return _la_primera(accion, true)


func tecla_de(accion: StringName) -> InputEvent:
	return _teclas.de(accion) if accion in _teclas.acciones() else _la_primera(accion, false)


## Si se le puede poner otra tecla, u otro botón jugando con mando.
func se_cambia(accion: StringName) -> bool:
	return accion in _en_uso().acciones()


func repetida(accion: StringName) -> bool:
	return se_cambia(accion) and _en_uso().repetida(accion)


func cambiar(accion: StringName, evento: InputEvent) -> void:
	(_botones if _es_de_mando(evento) else _teclas).poner(accion, evento)
	_aplicar()
	_guardar()


## Las teclas de serie, o los botones jugando con mando. Con `salvo`, lo que traiga va por encima.
func restaurar(salvo: Dictionary[StringName, InputEvent] = {}) -> void:
	_en_uso().restaurar(salvo)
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
	if evento is InputEventJoypadButton:
		var del_mando: InputEventJoypadButton = evento
		return _boton_del_mando(del_mando.button_index) if del_mando.button_index in BOTONES_DEL_MANDO else null
	if evento is InputEventJoypadMotion:
		var movimiento: InputEventJoypadMotion = evento
		return _eje_del_mando(movimiento.axis, movimiento.axis_value) if movimiento.axis in EJES_DEL_MANDO else null
	return null


func _en_uso() -> Teclas:
	return _botones if con_mando() else _teclas


func _aplicar() -> void:
	for accion in _teclas.acciones():
		_sustituir(accion, _teclas.de(accion))
	for accion in _botones.acciones():
		_sustituir(accion, _botones.de(accion))
	cambiados.emit()


## Una tecla quita solo las teclas que hubiera, y un botón del mando, solo los del mando.
func _sustituir(accion: StringName, nuevo: InputEvent) -> void:
	for evento in InputMap.action_get_events(accion):
		if _es_de_mando(evento) == _es_de_mando(nuevo):
			InputMap.action_erase_event(accion, evento)
	InputMap.action_add_event(accion, nuevo)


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
	for accion in _botones.acciones():
		var evento := _botones.de(accion)
		if evento is InputEventJoypadButton:
			archivo.set_value(SECCION_DEL_MANDO, accion, {"boton": (evento as InputEventJoypadButton).button_index})
		else:
			var eje: InputEventJoypadMotion = evento
			archivo.set_value(SECCION_DEL_MANDO, accion, {"eje": eje.axis, "hacia": eje.axis_value})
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
	for accion in _botones.acciones():
		var guardado: Variant = archivo.get_value(SECCION_DEL_MANDO, accion, {})
		if not guardado is Dictionary:
			continue
		var boton: Variant = guardado.get("boton", JOY_BUTTON_INVALID)
		var eje: Variant = guardado.get("eje", JOY_AXIS_INVALID)
		var hacia: Variant = guardado.get("hacia", 0.0)
		if boton is int and boton in BOTONES_DEL_MANDO:
			_botones.poner(accion, _boton_del_mando(boton))
		elif eje is int and eje in EJES_DEL_MANDO and hacia is float and not is_zero_approx(hacia):
			_botones.poner(accion, _eje_del_mando(eje, hacia))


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


func _boton_del_mando(cual: JoyButton) -> InputEventJoypadButton:
	var boton := InputEventJoypadButton.new()
	boton.device = -1
	boton.button_index = cual
	return boton


## Un gatillo, o un stick hacia un lado. De cuánto se haya movido solo importa hacia dónde.
func _eje_del_mando(cual: JoyAxis, hacia: float) -> InputEventJoypadMotion:
	var eje := InputEventJoypadMotion.new()
	eje.device = -1
	eje.axis = cual
	eje.axis_value = signf(hacia)
	return eje
