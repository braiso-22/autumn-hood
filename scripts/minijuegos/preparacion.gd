class_name Preparacion
extends Control
## La pantalla en la que se elige a qué se juega y con quién. Cada uno se une pulsando su botón. Recuerda lo último que se eligió y los nombres.

signal elegida
## Han elegido otro juego: hay que enseñar su campo.
signal cambia_de_juego
signal se_van

const ARCHIVO := "user://minijuegos.cfg"
const SECCION := "partida"
const NOMBRES := "nombres"
const LARGO_DEL_NOMBRE := 12
## En el orden de Partida.Cual, igual que lo que se explica de cada uno.
const NOMBRES_DE_LOS_JUEGOS: Array[String] = ["Fútbol", "Pilla pilla con bombas", "Lluvia de bombas", "Batalla en el hielo"]
const EXPLICACIONES: Array[String] = [
	"Mete el balón en la portería del otro equipo. No hay fueras: el seto lo devuelve.",
	(
		"Patea una bomba y dale con ella a un rival: un punto. Si le das una patada a él, se queda sin aguante. "
		+ "Las que nadie aprovecha explotan solas."
	),
	"Las bombas explotan a los dos segundos de caer. Cada uno tiene tres vidas, y gana quien quede en pie. Una patada a un rival lo deja sin aguante.",
	(
		"Congela a un rival con una bola de nieve y échalo al agua, a empujones o a patadas. Si te congelan a ti, "
		+ "aporrea la patada para soltarte antes."
	),
]

const EN_SOLITARIO := "Tú y las bombas: explotan a los dos segundos de caer y tienes tres vidas. Aguanta todo lo que puedas."
const EN_SOLITARIO_OPCION := 2

@export var fila: PackedScene
@export var ajustes: AjustesMinijuegos

var partida: Partida
## Los nombres que se han puesto, por orden de llegada.
var _puestos: Dictionary[int, String] = {}
var _filas: Array[FilaDeParticipante] = []

@onready var _juego: Opcion = %Juego
@onready var _bandos: Opcion = %Bandos
@onready var _minutos: Opcion = %Minutos
@onready var _npcs: Opcion = %Npcs
@onready var _nivel: Opcion = %Nivel
@onready var _explicacion: Label = %Explicacion
@onready var _cartel_del_record: Control = %CartelDelRecord
@onready var _record: Label = %Record
@onready var _gente: VBoxContainer = %Gente
@onready var _como_unirse: Label = %ComoUnirse
@onready var _empezar: Button = %Empezar
@onready var _volver: Button = %Volver


func _ready() -> void:
	partida = Partida.new(ajustes)
	_leer()
	for i in Partida.EN_TOTAL:
		var nueva: FilaDeParticipante = fila.instantiate()
		_gente.add_child(nueva)
		_filas.append(nueva)
		nueva.renombrado.connect(_al_renombrar.bind(i))
		nueva.cambia_de_equipo.connect(_al_cambiar_de_equipo.bind(i))
		nueva.se_va.connect(_al_quitar.bind(i))
	_juego.cambiada.connect(_al_cambiar_de_juego)
	_bandos.cambiada.connect(_elegir.bind(_poner_bandos))
	_minutos.cambiada.connect(_elegir.bind(func(cual: int) -> void: partida.minutos = ajustes.minutos[cual]))
	_npcs.cambiada.connect(_elegir.bind(func(cual: int) -> void: partida.poner_npcs(cual)))
	_nivel.cambiada.connect(_elegir.bind(func(cual: int) -> void: partida.nivel = cual))
	_empezar.pressed.connect(_al_empezar)
	_volver.pressed.connect(se_van.emit)
	_entrar(Aparato.el_de_ahora())


func abrir() -> void:
	show()
	_dibujar()
	_empezar.grab_focus()


## Antes que los menús: con el botón con el que alguien se une no se elige nada.
func _input(evento: InputEvent) -> void:
	if not is_visible_in_tree() or Viaje.visible or (evento is InputEventKey and get_viewport().gui_get_focus_owner() is LineEdit):
		return
	# Sin nadie dentro, los demás botones del mando hacen falta para moverse por la pantalla.
	if partida.personas.is_empty() and evento is InputEventJoypadButton and (evento as InputEventJoypadButton).button_index != JOY_BUTTON_START:
		return
	var nuevo := Aparato.que_llama(evento)
	if nuevo and _entrar(nuevo):
		get_viewport().set_input_as_handled()


func _unhandled_input(evento: InputEvent) -> void:
	if is_visible_in_tree() and not Viaje.visible and evento.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		se_van.emit()


func _entrar(aparato: Aparato) -> bool:
	var sitio := partida.personas.size()
	if partida.entrar(aparato, _puestos.get(sitio, _de_serie(sitio))) == null:
		return false
	_dibujar()
	return true


func _de_serie(sitio: int) -> String:
	return "J%d" % (sitio + 1)


func _elegir(cual: int, poner: Callable) -> void:
	poner.call(cual)
	_dibujar()


func _poner_bandos(cual: int) -> void:
	partida.jugar_en_solitario(cual == EN_SOLITARIO_OPCION)
	if cual != EN_SOLITARIO_OPCION:
		partida.bombas_por_equipos = cual == 1


## A los demás juegos no se puede jugar en solitario.
func _al_cambiar_de_juego(cual: int) -> void:
	partida.jugar_en_solitario(false)
	partida.cual = cual as Partida.Cual
	_dibujar()
	cambia_de_juego.emit()


## Sin nombre, el de serie.
func _al_renombrar(nombre: String, sitio: int) -> void:
	var limpio := nombre.strip_edges()
	partida.personas[sitio].nombre = limpio if limpio else _de_serie(sitio)
	if limpio:
		_puestos[sitio] = limpio
	else:
		_puestos.erase(sitio)


func _al_cambiar_de_equipo(sitio: int) -> void:
	partida.personas[sitio].equipo = 1 - partida.personas[sitio].equipo
	_dibujar()


func _al_quitar(sitio: int) -> void:
	partida.salir(partida.personas[sitio])
	_renombrar()
	_dibujar()
	_empezar.grab_focus()


## Los de detrás corren un sitio. A quien no se ha puesto nombre le toca el de su sitio nuevo.
func _renombrar() -> void:
	for i in partida.personas.size():
		var persona := partida.personas[i]
		if range(Partida.PERSONAS).any(func(sitio: int) -> bool: return persona.nombre == _de_serie(sitio)):
			persona.nombre = _de_serie(i)


func _al_empezar() -> void:
	if not partida.lo_que_falta().is_empty():
		return
	_guardar()
	elegida.emit()


func _dibujar() -> void:
	if not is_node_ready():
		return
	var futbol := partida.cual == Partida.Cual.FUTBOL
	_juego.poner(NOMBRES_DE_LOS_JUEGOS, partida.cual)
	var solo := partida.en_solitario()
	var bandos: Array[String] = ["Todos contra todos", "Por equipos"]
	if partida.cabe_en_solitario():
		bandos.append("Solo, a por el récord")
	_bandos.poner(bandos, EN_SOLITARIO_OPCION if solo else 1 if partida.por_equipos() else 0)
	_dejar_elegir(_bandos, not futbol)
	_dejar_elegir(_minutos, partida.a_tiempo())
	_minutos.poner(_textos(ajustes.minutos.map(func(m: int) -> String: return "%d min" % m)), ajustes.minutos.find(partida.minutos))
	_npcs.poner(_textos(range(partida.caben() + 1).map(func(n: int) -> String: return str(n))), partida.npcs())
	_nivel.poner(_textos(ajustes.niveles.map(func(n: AjustesNpc) -> String: return n.nombre)), partida.nivel)
	_nivel.disabled = partida.npcs() == 0
	_explicacion.text = EN_SOLITARIO if solo else EXPLICACIONES[partida.cual]
	_dibujar_el_record()
	var todos := partida.todos()
	for i in _filas.size():
		_filas[i].visible = i < todos.size()
		if i < todos.size():
			_filas[i].poner(todos[i], partida.por_equipos())
	_como_unirse.text = _quien_falta()
	var falta := partida.lo_que_falta()
	_empezar.text = falta if falta else "¡A mirar!" if partida.personas.is_empty() else "¡A por el récord!" if solo else "¡A jugar!"
	_empezar.disabled = not falta.is_empty()


## Solo en la lluvia, se vaya a jugar solo o no. En los demás juegos deja su hueco, para que al cambiar no se mueva la pantalla.
func _dibujar_el_record() -> void:
	_cartel_del_record.modulate.a = 1.0 if partida.cual == Partida.Cual.LLUVIA else 0.0
	var record := RecordDeLluvia.mejor()
	_record.text = "Récord en solitario: %s" % (RecordDeLluvia.en_texto(record) if record > 0.0 else "todavía no hay")


func _dejar_elegir(opcion: Opcion, se_puede: bool) -> void:
	opcion.disabled = not se_puede
	opcion.focus_mode = Control.FOCUS_ALL if se_puede else Control.FOCUS_NONE


func _quien_falta() -> String:
	if partida.personas.size() == Partida.PERSONAS:
		return "Ya estáis todos"
	var estan := partida.personas.map(func(p: Participante) -> Aparato.Tipo: return p.aparato.tipo)
	var nadie := estan.is_empty()
	var maneras: Array[String] = ["Start en un mando" if nadie else "cualquier botón de un mando"]
	if not Aparato.Tipo.FLECHAS in estan:
		maneras.push_front("L (con las flechas)")
	if not Aparato.Tipo.TECLADO in estan:
		maneras.push_front("F (con el teclado)")
	return ("Para unirse: " if nadie else "Para unirse alguien más: ") + " o ".join(maneras)


func _textos(lista: Array) -> Array[String]:
	var textos: Array[String] = []
	textos.assign(lista)
	return textos


func _guardar() -> void:
	var archivo := ConfigFile.new()
	archivo.set_value(SECCION, "juego", partida.cual)
	archivo.set_value(SECCION, "bombas_por_equipos", partida.bombas_por_equipos)
	archivo.set_value(SECCION, "en_solitario", partida.en_solitario())
	archivo.set_value(SECCION, "minutos", partida.minutos)
	archivo.set_value(SECCION, "nivel", partida.nivel)
	for sitio: int in _puestos:
		archivo.set_value(NOMBRES, str(sitio), _puestos[sitio])
	var error := archivo.save(ARCHIVO)
	if error != OK:
		push_warning("No se ha podido guardar lo elegido en los minijuegos: %s" % error_string(error))


## Lo que falte o no se entienda se queda como de serie.
func _leer() -> void:
	var archivo := ConfigFile.new()
	if archivo.load(ARCHIVO) != OK:
		return
	var cual: Variant = archivo.get_value(SECCION, "juego", partida.cual)
	if cual in Partida.Cual.values():
		partida.cual = cual
	partida.bombas_por_equipos = archivo.get_value(SECCION, "bombas_por_equipos", false) == true
	# Antes de que entre nadie: al entrar la primera persona se queda sola.
	if archivo.get_value(SECCION, "en_solitario", false) == true:
		partida.poner_npcs(0)
	var minutos: Variant = archivo.get_value(SECCION, "minutos", partida.minutos)
	if minutos in ajustes.minutos:
		partida.minutos = minutos
	var nivel: Variant = archivo.get_value(SECCION, "nivel", partida.nivel)
	if nivel in range(ajustes.niveles.size()):
		partida.nivel = nivel
	for sitio in Partida.PERSONAS:
		var nombre: Variant = archivo.get_value(NOMBRES, str(sitio), "")
		if nombre is String and not (nombre as String).strip_edges().is_empty():
			_puestos[sitio] = (nombre as String).left(LARGO_DEL_NOMBRE)
