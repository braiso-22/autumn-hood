class_name TeclaDeAccion
extends PanelContainer
## Dibuja la tecla que tenga puesta una acción: su letra, la barra del espacio o un ratón con el botón marcado. Cambia con ella.
## Jugando con mando dibuja su botón.

## Las que no son una letra y no se entienden con el nombre que les da Godot.
const NOMBRES: Dictionary[Key, String] = {
	KEY_LEFT: "←", KEY_UP: "↑", KEY_RIGHT: "→", KEY_DOWN: "↓",
	KEY_SHIFT: "Mayús", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_ESCAPE: "Esc", KEY_ENTER: "Intro", KEY_KP_ENTER: "Intro",
	KEY_TAB: "Tab", KEY_BACKSPACE: "Borrar", KEY_DELETE: "Supr", KEY_INSERT: "Ins", KEY_CAPSLOCK: "Bloq Mayús",
	KEY_HOME: "Inicio", KEY_END: "Fin", KEY_PAGEUP: "Re Pág", KEY_PAGEDOWN: "Av Pág",
}

@export var accion: StringName:
	set(cual):
		accion = cual
		if is_node_ready():
			_dibujar()

## El borde que se le pone si otra acción lleva la misma tecla. Sin él, no avisa.
@export var si_se_repite: StyleBox

@onready var _letra: Label = %Letra
@onready var _barra: Control = %Barra
@onready var _del_raton: Control = %DelRaton
@onready var _raton: Raton = %Raton
@onready var _del_mando: Control = %DelMando
@onready var _boton_de_mando: BotonDeMando = %BotonDeMando
@onready var _estilo := get_theme_stylebox(&"panel")


func _ready() -> void:
	Controles.cambiados.connect(_dibujar)
	_dibujar()


func _dibujar() -> void:
	var con_mando := Controles.con_mando()
	var evento := Controles.boton_de(accion) if con_mando else Controles.tecla_de(accion)
	if si_se_repite and Controles.repetida(accion):
		add_theme_stylebox_override(&"panel", si_se_repite)
	else:
		add_theme_stylebox_override(&"panel", _estilo)
	var tecla := evento as InputEventKey
	var boton := evento as InputEventMouseButton
	_barra.visible = tecla != null and tecla.physical_keycode == KEY_SPACE
	_del_raton.visible = boton != null
	_del_mando.visible = con_mando
	_letra.visible = tecla != null and not _barra.visible
	if con_mando:
		_boton_de_mando.boton = evento
	elif boton:
		_raton.boton = boton.button_index
	elif tecla:
		_letra.text = nombre_de(tecla)


static func nombre_de(tecla: InputEventKey) -> String:
	var letra := _segun_el_teclado(tecla)
	if letra in NOMBRES:
		return NOMBRES[letra]
	# Las que escriben algo son directamente su carácter; las demás llevan una marca.
	if letra & KEY_SPECIAL == 0:
		return char(letra).to_upper()
	return OS.get_keycode_string(letra).replace("Kp ", "Num ")


## La misma tecla escribe una letra u otra según el idioma del teclado. El navegador no lo dice, así que allí vale la que se vio al pulsarla.
static func _segun_el_teclado(tecla: InputEventKey) -> Key:
	# Las de los menús, que no se cambian, no van por su sitio.
	if tecla.physical_keycode == KEY_NONE:
		return tecla.keycode
	if OS.has_feature("web"):
		return tecla.key_label if tecla.key_label != KEY_NONE else tecla.physical_keycode
	return DisplayServer.keyboard_get_label_from_physical(tecla.physical_keycode)
