class_name FilaDeVolumen
extends Control
## Una categoría de sonidos y su volumen. Al moverlo suena un ejemplo, para ajustarlo de oído: con el juego parado no se oye nada más.

## El bus de audio. «Master» es el general.
@export var categoria: StringName
@export var nombre: String
@export var ejemplo: AudioStream

@onready var _nombre: Label = %Nombre
@onready var _barra: Slider = %Barra
@onready var _cuanto: Label = %Cuanto
@onready var _sonido: AudioStreamPlayer = %Sonido
@onready var _reloj := Timer.new()


func _ready() -> void:
	_nombre.text = nombre
	_sonido.stream = ejemplo
	_sonido.bus = categoria
	_reloj.one_shot = true
	_reloj.timeout.connect(_sonido.stop)
	add_child(_reloj)
	visibility_changed.connect(_al_esconderse)
	_barra.value_changed.connect(_mover)
	Volumenes.cambiados.connect(_poner)
	_poner()


func elegir() -> void:
	_barra.grab_focus()


func _mover(volumen: float) -> void:
	Volumenes.cambiar(categoria, volumen)
	# Arrastrando llegan muchos cambios seguidos, y lo que ya suena cambia de volumen solo.
	if not _sonido.playing:
		_sonido.play()
	# Los hay que se repiten sin fin, como la maraca: al dejar de moverlo, suenan una vez más y se paran.
	_reloj.start(ejemplo.get_length())


## Al volver a los botones, o al cerrar el menú, no se queda nada sonando.
func _al_esconderse() -> void:
	if not is_visible_in_tree():
		_reloj.stop()
		_sonido.stop()


func _poner() -> void:
	_barra.set_value_no_signal(Volumenes.de(categoria))
	_cuanto.text = "%d %%" % roundi(_barra.value * 100.0)
