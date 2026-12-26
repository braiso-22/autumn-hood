class_name Aparato
extends RefCounted
## Con lo que juega una persona cuando hay varias: el teclado de siempre, la otra mitad del teclado o un mando. Tiene sus propias acciones,
## copiadas de las del juego, así que respeta las teclas y los botones que se hayan cambiado.

enum Tipo { TECLADO, FLECHAS, MANDO }

const ANDAR: Array[StringName] = [&"mover_arriba", &"mover_izquierda", &"mover_abajo", &"mover_derecha"]
const CORRER := &"correr"
const PATADA := &"patada"
## Las de la otra mitad del teclado, en el orden de arriba.
const DE_LAS_FLECHAS: Dictionary[StringName, Key] = {
	&"mover_arriba": KEY_UP, &"mover_izquierda": KEY_LEFT, &"mover_abajo": KEY_DOWN, &"mover_derecha": KEY_RIGHT, CORRER: KEY_K, PATADA: KEY_L,
}
## Además de la de siempre, el teclado patea con esta, por si el ratón le queda lejos.
const OTRA_PATADA := KEY_F
## Los nombres de los botones por el sitio que ocupan, que es como se dibujan en los controles.
const SITIOS: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "abajo", JOY_BUTTON_B: "derecha", JOY_BUTTON_X: "izquierda", JOY_BUTTON_Y: "arriba",
	JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R",
}
## Los que valen para unirse. El de pausa también, que es el que se pulsa en casi todos los juegos.
const PARA_ENTRAR: Array[JoyButton] = [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START]

var tipo: Tipo
## Qué mando es, si es uno.
var mando := -1


func _init(cual: Tipo, que_mando := -1) -> void:
	tipo = cual
	mando = que_mando


## El que acaba de pulsar algo de lo que sirve para unirse a la partida, o null.
static func que_llama(evento: InputEvent) -> Aparato:
	if not evento.is_pressed() or evento.is_echo():
		return null
	if evento is InputEventJoypadButton:
		return Aparato.new(Tipo.MANDO, evento.device) if (evento as InputEventJoypadButton).button_index in PARA_ENTRAR else null
	if evento is InputEventKey:
		match (evento as InputEventKey).physical_keycode:
			OTRA_PATADA:
				return Aparato.new(Tipo.TECLADO)
			KEY_L:
				return Aparato.new(Tipo.FLECHAS)
	return null


## Con el que se está jugando ahora mismo.
static func el_de_ahora() -> Aparato:
	return Aparato.new(Tipo.MANDO, Controles.mando()) if Controles.con_mando() else Aparato.new(Tipo.TECLADO)


func es_el_mismo(otro: Aparato) -> bool:
	return tipo == otro.tipo and mando == otro.mando


func manejo() -> ManejoDePersona:
	aplicar()
	return ManejoDePersona.new(_detras())


## Pone sus acciones según estén ahora los controles. Lo que se esté pulsando se suelta, así que no vale a media jugada.
func aplicar() -> void:
	for accion: StringName in ANDAR + [CORRER, PATADA]:
		var suya := StringName(accion + _detras())
		if InputMap.has_action(suya):
			InputMap.erase_action(suya)
		InputMap.add_action(suya, InputMap.action_get_deadzone(accion))
		for evento in _eventos(accion):
			InputMap.action_add_event(suya, evento)


func quitar() -> void:
	for accion: StringName in ANDAR + [CORRER, PATADA]:
		var suya := StringName(accion + _detras())
		if InputMap.has_action(suya):
			InputMap.erase_action(suya)


func nombre() -> String:
	match tipo:
		Tipo.TECLADO:
			return "Teclado"
		Tipo.FLECHAS:
			return "Flechas"
	return "Mando %d" % (mando + 1)


## Cómo se anda, se corre y se patea con él, en una línea.
func ayuda() -> String:
	var andar := "Stick"
	if tipo == Tipo.TECLADO:
		andar = "".join(ANDAR.map(func(accion: StringName) -> String: return _nombre_de(Controles.tecla_de(accion))))
	elif tipo == Tipo.FLECHAS:
		andar = "Flechas"
	var patear := _eventos(PATADA).map(_nombre_de)
	return "%s · %s corre · %s patea" % [andar, _nombre_de(_eventos(CORRER)[0]), " o ".join(patear)]


func vibrar(fuerza: float, segundos: float) -> void:
	if tipo == Tipo.MANDO:
		Input.start_joy_vibration(mando, fuerza * 0.6, fuerza, segundos)


func _detras() -> String:
	return "@%d_%d" % [tipo, mando + 1]


func _eventos(accion: StringName) -> Array[InputEvent]:
	var suyos: Array[InputEvent] = []
	if tipo == Tipo.FLECHAS:
		return [_tecla(DE_LAS_FLECHAS[accion])]
	for evento in InputMap.action_get_events(accion):
		if (evento is InputEventJoypadButton or evento is InputEventJoypadMotion) == (tipo == Tipo.MANDO):
			var copia: InputEvent = evento.duplicate()
			copia.device = mando
			suyos.append(copia)
	if tipo == Tipo.TECLADO and accion == PATADA and _libre(OTRA_PATADA):
		suyos.append(_tecla(OTRA_PATADA))
	return suyos


## Que no la use ya ninguna otra cosa de las que se hacen aquí.
func _libre(tecla: Key) -> bool:
	for accion: StringName in ANDAR + [CORRER, PATADA]:
		var puesta := Controles.tecla_de(accion) as InputEventKey
		if puesta and puesta.physical_keycode == tecla:
			return false
	return true


func _tecla(sitio: Key) -> InputEventKey:
	var tecla := InputEventKey.new()
	tecla.device = -1
	tecla.physical_keycode = sitio
	return tecla


func _nombre_de(evento: InputEvent) -> String:
	if evento is InputEventKey:
		var tecla: InputEventKey = evento
		return "Espacio" if tecla.physical_keycode == KEY_SPACE else TeclaDeAccion.nombre_de(tecla)
	if evento is InputEventMouseButton:
		match (evento as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT:
				return "clic"
			MOUSE_BUTTON_RIGHT:
				return "clic derecho"
		return "ratón"
	if evento is InputEventJoypadButton:
		return SITIOS.get((evento as InputEventJoypadButton).button_index, "botón")
	var eje := (evento as InputEventJoypadMotion).axis
	return {JOY_AXIS_TRIGGER_LEFT: "gatillo izquierdo", JOY_AXIS_TRIGGER_RIGHT: "gatillo derecho"}.get(eje, "stick derecho")
