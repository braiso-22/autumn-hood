class_name FilaDeParticipante
extends HBoxContainer
## Uno de los que van a jugar: su distintivo, su nombre y con qué juega. A las personas se les cambia el nombre y el equipo, y se las quita.

signal renombrado(nombre: String)
signal cambia_de_equipo
signal se_va

@onready var _emblema: Emblema = %Emblema
@onready var _nombre: LineEdit = %Nombre
@onready var _nombre_fijo: Label = %NombreFijo
@onready var _con_que: Label = %ConQue
@onready var _equipo: Button = %Equipo
@onready var _quitar: Button = %Quitar


func _ready() -> void:
	_nombre.text_changed.connect(renombrado.emit)
	_nombre.text_submitted.connect(func(_texto: String) -> void: _nombre.release_focus())
	_equipo.pressed.connect(cambia_de_equipo.emit)
	_quitar.pressed.connect(se_va.emit)


func poner(quien: Participante, con_equipos: bool, se_puede_quitar: bool) -> void:
	var persona := quien.es_persona()
	_emblema.distintivo = quien.distintivo
	_nombre.visible = persona
	_nombre_fijo.visible = not persona
	if _nombre.text != quien.nombre:
		_nombre.text = quien.nombre
	_nombre_fijo.text = quien.nombre
	_con_que.text = quien.aparato.ayuda() if persona else "NPC"
	_equipo.visible = persona and con_equipos
	_quitar.visible = persona and se_puede_quitar
