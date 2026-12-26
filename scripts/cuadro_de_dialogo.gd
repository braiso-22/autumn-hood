class_name CuadroDeDialogo
extends PanelContainer
## Muestra un diálogo letra a letra. La acción principal completa la página, pasa a la siguiente o lo cierra.

signal abierto
signal cerrado

@export_range(1.0, 200.0, 1.0, "suffix:letras/s") var rapidez := 45.0

var _dialogo: Dialogo
var _pagina := 0
var _letras := 0.0

@onready var _texto: Label = %Texto
@onready var _seguir: Control = %Seguir


func _ready() -> void:
	hide()
	set_process(false)


func abrir(dialogo: Dialogo) -> void:
	_dialogo = dialogo
	_mostrar_pagina(0)
	show()
	set_process(true)
	abierto.emit()


func _process(delta: float) -> void:
	_letras += rapidez * delta
	_texto.visible_characters = mini(int(_letras), _texto.get_total_character_count())
	_seguir.modulate.a = 1.0 if _pagina_completa() else 0.0


func _unhandled_input(evento: InputEvent) -> void:
	if not visible or not Input.is_action_just_pressed_by_event(&"accion_principal", evento):
		return
	get_viewport().set_input_as_handled()
	if not _pagina_completa():
		_letras = _texto.get_total_character_count()
	elif _pagina + 1 < _dialogo.paginas.size():
		_mostrar_pagina(_pagina + 1)
	else:
		_cerrar()


func _mostrar_pagina(numero: int) -> void:
	_pagina = numero
	_letras = 0.0
	_texto.text = _dialogo.paginas[numero]
	_texto.visible_characters = 0
	_seguir.modulate.a = 0.0


func _pagina_completa() -> bool:
	return _letras >= _texto.get_total_character_count()


func _cerrar() -> void:
	hide()
	set_process(false)
	cerrado.emit()
