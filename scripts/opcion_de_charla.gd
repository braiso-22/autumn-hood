class_name OpcionDeCharla
extends Button
## Un botón de la charla con la tecla que lo pulsa. Pasar el ratón por encima también lo selecciona, para que solo haya uno marcado.

## La de «accion» sale aunque no esté seleccionado, porque funciona siempre.
@export var siempre := false
@export var accion := &"accion_principal"

@onready var _tecla: TeclaDeAccion = %Tecla


func _ready() -> void:
	_tecla.accion = accion
	_tecla.visible = siempre
	focus_entered.connect(_tecla.show)
	focus_exited.connect(func() -> void: _tecla.visible = siempre)
	mouse_entered.connect(grab_focus)
