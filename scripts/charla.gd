class_name Charla
extends Control
## La conversación con un vecino: se le escribe lo que se quiera, y contesta en el cuadro de diálogo. Si no está claro qué se le ha preguntado, se
## elige entre lo más parecido. Con el mando no se escribe: se elige siempre entre unas cuantas.
## Con quién se habla se decide conectando a «hablar_con» los vecinos de la escena.

@export var jugador: Jugador
@export var camara: CamaraSeguimiento
@export var cuadro: CuadroDeDialogo
@export var ajustes: AjustesCharla
## Lo que tarda la cámara en ir hacia el vecino, y en volver.
@export_range(0.05, 3.0, 0.05, "suffix:s") var al_acercarse := 0.7

## Null si no se está hablando con nadie.
var _conversacion: Conversacion
var _interpretes: Dictionary[Ficha, Interprete] = {}
## Lo que está diciendo es lo último.
var _se_despide := false
## La tecla con la que se ha cerrado el cuadro sigue pulsada, y no tiene que escribirse.
var _sin_soltar := false
## Se está eligiendo entre lo que puede haber querido decir.
var _dudando := false

@onready var _nombre: Control = %Nombre
@onready var _texto_del_nombre: Label = %TextoDelNombre
@onready var _caja: Control = %Caja
@onready var _aviso: Label = %Aviso
@onready var _opciones: Container = %Opciones
@onready var _entrada: LineEdit = %Entrada
@onready var _decir: Button = %Decir
@onready var _adios: Button = %Adios


func _ready() -> void:
	hide()
	_entrada.text_submitted.connect(_preguntar)
	_decir.pressed.connect(func() -> void: _preguntar(_entrada.text))
	_adios.pressed.connect(_acabar)
	cuadro.cerrado.connect(_al_callarse)
	cuadro.item_rect_changed.connect(_poner_el_nombre)
	Controles.cambiados.connect(_al_cambiar_los_controles)


func hablar_con(vecino: Vecino) -> void:
	_conversacion = vecino.conversar(jugador.memoria)
	if not _interpretes.has(vecino.ficha):
		_interpretes[vecino.ficha] = Interprete.new(vecino.ficha.respuestas, ajustes)
	_texto_del_nombre.text = vecino.ficha.nombre
	_se_despide = false
	camara.ver_desde(vecino.plano, al_acercarse)
	show()
	_que_diga(_conversacion.saludar())


func _input(evento: InputEvent) -> void:
	if not _esperando():
		return
	if evento is InputEventKey:
		if evento.is_echo() and _sin_soltar:
			get_viewport().set_input_as_handled()
			return
		_sin_soltar = false
	if evento.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_acabar()
	elif evento.is_action_pressed(&"ui_up") and _entrada.has_focus() and _opciones.visible:
		# La caja de texto se queda con las flechas.
		get_viewport().set_input_as_handled()
		(_opciones.get_child(-1) as Control).grab_focus()


## El menú de pausa se lleva el foco. Al volver, se recupera.
func _process(_delta: float) -> void:
	if _esperando() and get_viewport().gui_get_focus_owner() == null:
		_enfocar()


## Es el turno de quien juega.
func _esperando() -> bool:
	return _conversacion != null and _caja.visible


func _que_diga(dialogo: Dialogo) -> void:
	_caja.hide()
	_nombre.show()
	cuadro.abrir(dialogo)
	_poner_el_nombre()


## El cuadro libera al personaje al cerrarse, pero la charla sigue. También se cierra cuando no se habla con nadie.
func _al_callarse() -> void:
	if _conversacion == null:
		return
	if _se_despide:
		_acabar()
		return
	jugador.ocupar()
	_sin_soltar = true
	_dar_el_turno()


func _dar_el_turno() -> void:
	_nombre.hide()
	_entrada.clear()
	_ofrecer("", [])


func _preguntar(frase: String) -> void:
	if frase.strip_edges().is_empty():
		return
	var ficha := _conversacion.ficha
	var entendido := _interpretes[ficha].entender(frase, _conversacion.posibles())
	if entendido.opciones.is_empty():
		_que_diga(ficha.no_entiende)
	elif entendido.claro:
		_responder(entendido.opciones[0])
	else:
		_entrada.clear()
		_ofrecer("¿Quieres decir...?", entendido.opciones)


func _responder(respuesta: Respuesta) -> void:
	_se_despide = respuesta.se_despide
	_que_diga(_conversacion.dar(respuesta))


## Lo que se puede elegir. Sin nada que ofrecer y con el mando, unas cuantas preguntas, porque no se puede escribir.
func _ofrecer(aviso: String, respuestas: Array[Respuesta]) -> void:
	_dudando = not respuestas.is_empty()
	var con_mando := Controles.con_mando()
	if con_mando and not _dudando:
		respuestas = _conversacion.sugerencias(ajustes.sugerencias)
	_aviso.text = aviso
	_aviso.visible = not aviso.is_empty()
	_entrada.placeholder_text = "Por ejemplo: %s" % _conversacion.sugerencias(1)[0].pregunta
	_entrada.visible = not con_mando
	_decir.visible = not con_mando
	for viejo in _opciones.get_children():
		_opciones.remove_child(viejo)
		viejo.queue_free()
	for respuesta in respuestas:
		_poner_opcion(respuesta.pregunta, _responder.bind(respuesta))
	if _dudando and con_mando:
		_poner_opcion("Otra cosa", _dar_el_turno)
	_opciones.visible = _opciones.get_child_count() > 0
	_caja.show()
	_enfocar()


func _poner_opcion(texto: String, al_elegirla: Callable) -> void:
	var boton := Button.new()
	boton.text = texto
	boton.pressed.connect(al_elegirla)
	_opciones.add_child(boton)


## Escribiendo se sigue en la caja aunque haya opciones: se llega a ellas con el ratón o con las flechas.
func _enfocar() -> void:
	if _entrada.visible:
		_entrada.grab_focus()
	elif _opciones.get_child_count() > 0:
		(_opciones.get_child(0) as Control).grab_focus()
	else:
		_adios.grab_focus()


func _al_cambiar_los_controles() -> void:
	if _esperando() and _entrada.visible == Controles.con_mando():
		_dar_el_turno()


func _acabar() -> void:
	_conversacion = null
	_caja.hide()
	hide()
	camara.volver(al_acercarse)
	jugador.liberar()


## Pegado a la esquina del cuadro, que crece hacia arriba con lo que tenga que decir.
func _poner_el_nombre() -> void:
	_nombre.global_position = cuadro.global_position + Vector2(22.0, 8.0 - _nombre.size.y)
