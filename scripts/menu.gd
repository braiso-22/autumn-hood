class_name Menu
extends Control
## Menú sobre el juego parado y borroso: un primer botón, que cambia según para qué se use, quizá un segundo, los ajustes y salir.
## En los ajustes están los controles y el sonido. Funciona con el juego parado, así que su modo de proceso en la escena es «Always».

## Se ha pulsado el primer botón.
signal elegido
## Se ha pulsado el segundo.
signal segundo_elegido

@export var primero := "Seguir"
## Vacío si no hay segundo botón.
@export var segundo := ""
## En el de inicio, salir cierra el juego. En los demás, lleva al de inicio.
@export var de_inicio := false
## Lo que tarda en quedarse a negro al salir hacia el menú de inicio.
@export_range(0.1, 5.0, 0.1, "suffix:s") var al_irse := 0.4

@onready var _botones: Control = %Botones
@onready var _primero: Button = %Primero
@onready var _segundo: Button = %Segundo
@onready var _abrir_ajustes: Button = %AbrirAjustes
@onready var _salir: Button = %Salir
@onready var _ajustes: Control = %Ajustes
@onready var _abrir_controles: Button = %AbrirControles
@onready var _abrir_sonido: Button = %AbrirSonido
@onready var _volver: Button = %VolverDeAjustes
@onready var _controles: ListaDeControles = %Controles
@onready var _sonido: ListaDeVolumenes = %Sonido


func _ready() -> void:
	hide()
	_primero.text = primero
	_segundo.text = segundo
	_segundo.visible = not segundo.is_empty()
	# Una página no puede cerrarse sola.
	_salir.visible = not (de_inicio and OS.has_feature("web"))
	_primero.pressed.connect(elegido.emit)
	_segundo.pressed.connect(segundo_elegido.emit)
	_abrir_ajustes.pressed.connect(_ver.bind(_ajustes, _abrir_controles))
	_abrir_controles.pressed.connect(_ver_lista.bind(_controles))
	_abrir_sonido.pressed.connect(_ver_lista.bind(_sonido))
	_salir.pressed.connect(_al_salir)
	_volver.pressed.connect(volver)
	_controles.cerrada.connect(volver)
	_sonido.cerrada.connect(volver)


func abrir() -> void:
	get_tree().paused = true
	show()
	_ver(_botones, _primero)


func cerrar() -> void:
	get_tree().paused = false
	hide()


## Un paso atrás: de los controles o del sonido a los ajustes, y de los ajustes a los botones. Devuelve si había algo de lo que volver.
func volver() -> bool:
	if _botones.visible:
		return false
	if _ajustes.visible:
		_ver(_botones, _abrir_ajustes)
	else:
		_ver(_ajustes, _abrir_sonido if _sonido.visible else _abrir_controles)
	return true


func _al_salir() -> void:
	if de_inicio:
		get_tree().quit()
	else:
		Viaje.al_menu(al_irse)


## Solo esa parte, con ese botón elegido.
func _ver(parte: Control, boton: Button) -> void:
	_solo(parte)
	boton.grab_focus()


## Las listas eligen ellas su primera fila.
func _ver_lista(lista: Control) -> void:
	_solo(lista)
	lista.call(&"abrir")


func _solo(parte: Control) -> void:
	for cada: Control in [_botones, _ajustes, _controles, _sonido]:
		cada.visible = cada == parte
