class_name Menu
extends Control
## Menú sobre el juego parado y borroso: un primer botón, que cambia según para qué se use, los controles, el sonido y salir.
## Funciona con el juego parado, así que su modo de proceso en la escena es «Always».

## Se ha pulsado el primer botón.
signal elegido

@export var primero := "Seguir"

@onready var _botones: Control = %Botones
@onready var _primero: Button = %Primero
@onready var _abrir_controles: Button = %AbrirControles
@onready var _abrir_sonido: Button = %AbrirSonido
@onready var _salir: Button = %Salir
@onready var _controles: ListaDeControles = %Controles
@onready var _sonido: ListaDeVolumenes = %Sonido


func _ready() -> void:
	hide()
	_primero.text = primero
	# Una página no puede cerrarse sola.
	_salir.visible = not OS.has_feature("web")
	_primero.pressed.connect(elegido.emit)
	_abrir_controles.pressed.connect(_ver_controles)
	_abrir_sonido.pressed.connect(_ver_sonido)
	_salir.pressed.connect(func() -> void: get_tree().quit())
	_controles.cerrada.connect(volver)
	_sonido.cerrada.connect(volver)


func abrir() -> void:
	get_tree().paused = true
	show()
	_controles.hide()
	_sonido.hide()
	_botones.show()
	_primero.grab_focus()


func cerrar() -> void:
	get_tree().paused = false
	hide()


## De los controles o del sonido se vuelve a los botones. Devuelve si había algo de lo que volver.
func volver() -> bool:
	if _botones.visible:
		return false
	var desde := _abrir_sonido if _sonido.visible else _abrir_controles
	_controles.hide()
	_sonido.hide()
	_botones.show()
	desde.grab_focus()
	return true


func _ver_controles() -> void:
	_botones.hide()
	_controles.abrir()


func _ver_sonido() -> void:
	_botones.hide()
	_sonido.abrir()
