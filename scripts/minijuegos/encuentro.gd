class_name Encuentro
extends Node
## Una partida de un minijuego, de la cuenta atrás al resultado: pone a los personajes, lleva el reloj y el marcador, y saca las pantallas.
## Las reglas de lo que se juega son del juego. Con empate al acabar el tiempo se sigue, y decide el siguiente punto. Si no va a tiempo, se acaba
## en cuanto alguien gana.

## Se ha acabado, o lo han dejado a medias.
signal acabado(que: Despues)

enum Despues { REVANCHA, CAMBIAR, AL_MENU }

const PRORROGA := "¡Decide el siguiente!"
## Las partes de la música: la tranquila y la rápida.
const DEPRISA := 1

@export var concursante: PackedScene
@export var etiqueta: PackedScene
@export var ajustes: AjustesMinijuegos

var _juego: Juego
var _camara: CamaraDeGrupo
var _partida: Partida
var _marcador: Marcador
var _concursantes: Array[Concursante] = []
var _quedan := 0.0
var _lleva := 0.0
## Corre el tiempo y valen los puntos.
var _jugando := false
var _deprisa := false
var _paso_de_la_noticia: Tween
## El que hay que batir al jugar en solitario. Cero si no hay, o si ya se ha avisado de que lo ha pasado.
var _por_batir := 0.0

@onready var _etiquetas: Control = %Etiquetas
@onready var _panel: PanelDeMarcador = %Panel
@onready var _aviso: Label = %Aviso
@onready var _noticia: Label = %Noticia
@onready var _final: PanelFinal = %Final
@onready var _menu: Menu = %Menu
@onready var _pausa: Pausa = $Pausa
@onready var _musica: AudioStreamPlayer = $Musica
@onready var _tic: AudioStreamPlayer = $Tic
@onready var _silbato: AudioStreamPlayer = $Silbato
@onready var _siu: AudioStreamPlayer = $Siu
@onready var _tanto: AudioStreamPlayer = $Tanto
@onready var _fiesta: AudioStreamPlayer = $Fiesta


func _ready() -> void:
	_aviso.hide()
	_noticia.modulate.a = 0.0
	_menu.elegido.connect(_menu.cerrar)
	_menu.segundo_elegido.connect(_dejarlo)
	_menu.hidden.connect(_poner_controles)
	_final.revancha.connect(acabado.emit.bind(Despues.REVANCHA))
	_final.cambiar.connect(acabado.emit.bind(Despues.CAMBIAR))
	_final.al_menu.connect(acabado.emit.bind(Despues.AL_MENU))
	Input.joy_connection_changed.connect(_al_conectar_o_desconectar)


func _exit_tree() -> void:
	for cada in _concursantes:
		if cada.datos.es_persona():
			cada.datos.aparato.quitar()


## Lo deja todo colocado y quieto. El juego ya está en la escena.
func preparar(juego: Juego, partida: Partida, camara: CamaraDeGrupo) -> void:
	_juego = juego
	_partida = partida
	_camara = camara
	for quien in partida.todos():
		_concursantes.append(_nuevo(quien))
	if juego.musica:
		_musica.stream = juego.musica
	_juego.preparar(_concursantes, ajustes.niveles[partida.nivel])
	_juego.punto.connect(_al_puntuar)
	_juego.novedad.connect(_al_cambiar_algo)
	_juego.colocar()
	_seguir_a_los_que_juegan()
	_marcador = _juego.nuevo_marcador(partida.bandos().size())
	_panel.preparar(_marcador, partida.bandos())
	_quedan = partida.minutos * 60.0
	if partida.a_tiempo():
		_panel.poner_tiempo(_quedan)
	else:
		_panel.poner_lo_que_va(0.0)
	if partida.en_solitario():
		_por_batir = RecordDeLluvia.mejor()
		if _por_batir > 0.0:
			_panel.poner_record(RecordDeLluvia.en_texto(_por_batir))


func empezar() -> void:
	_musica.play()
	_sacar(3)


func _process(delta: float) -> void:
	if not _jugando:
		return
	_lleva += delta
	var apremia := _juego.apremia()
	if _partida.a_tiempo():
		_quedan = maxf(_quedan - delta, 0.0)
		_panel.poner_tiempo(_quedan, PRORROGA if _marcador.gana() < 0 else "")
		apremia = _quedan <= ajustes.ultimos_segundos
	else:
		_panel.poner_lo_que_va(_lleva)
	if _por_batir > 0.0 and RecordDeLluvia.en_decimas(_lleva) > _por_batir:
		_por_batir = 0.0
		_tanto.play()
		_contar_noticia("¡Has pasado tu récord! Aguanta")
	if apremia and not _deprisa:
		_deprisa = true
		(_musica.get_stream_playback() as AudioStreamPlaybackInteractive).switch_to_clip(DEPRISA)
	if (_quedan <= 0.0 or not _partida.a_tiempo()) and _marcador.gana() >= 0:
		_acabar()


func _nuevo(quien: Participante) -> Concursante:
	var nuevo: Concursante = concursante.instantiate()
	if _juego.ajustes_del_jugador:
		# Antes de que entre: al entrar los reparte entre sus piezas.
		nuevo.jugador.ajustes = _juego.ajustes_del_jugador
	_juego.add_child(nuevo)
	nuevo.preparar(quien, _juego.ajustes_de_la_patada)
	var suya: Etiqueta = etiqueta.instantiate()
	suya.concursante = nuevo
	suya.camara = _camara
	_etiquetas.add_child(suya)
	return nuevo


func _sacar(desde: int) -> void:
	for numero in range(desde, 0, -1):
		_avisar(str(numero))
		_tic.play()
		await _esperar(ajustes.cada_numero)
	_avisar("¡Ya!", 0.7)
	_silbato.play()
	_juego.empezar()
	_jugando = true


func _al_puntuar(bando: int, autor: Concursante, noticia: String) -> void:
	if not _jugando:
		return
	_marcador.sumar(bando)
	if autor:
		autor.vibracion.celebrar()
	_camara.temblar(1.0 if not _juego.saca_tras_el_punto else 0.4)
	if not _juego.saca_tras_el_punto:
		_tanto.play()
		_contar_noticia(noticia)
		return
	_jugando = false
	_juego.parar()
	_siu.play()
	_avisar(noticia, ajustes.celebracion)
	await _esperar(ajustes.celebracion)
	if _quedan <= 0.0 and _marcador.gana() >= 0:
		_acabar()
		return
	await Viaje.a_oscuras(0.25, _juego.colocar)
	_sacar(2)


func _al_cambiar_algo(noticia: String) -> void:
	if not _jugando:
		return
	_camara.temblar(1.0)
	_seguir_a_los_que_juegan()
	if noticia:
		_contar_noticia(noticia)


## En solitario se ve el campo entero: de cerca no se sabría dónde caen las demás bombas.
func _seguir_a_los_que_juegan() -> void:
	if _partida.en_solitario():
		return
	var a_la_vista := _juego.a_la_vista()
	for cada in _concursantes:
		if not cada.fuera():
			a_la_vista.append(cada.jugador)
	_camara.seguir(a_la_vista)


func _acabar() -> void:
	_jugando = false
	var antes := RecordDeLluvia.mejor()
	var es_record := _partida.en_solitario() and RecordDeLluvia.intentar(_lleva)
	_juego.parar()
	_silbato.play()
	_avisar("¡Fin!", 1.2)
	create_tween().tween_property(_musica, ^"volume_linear", 0.0, 0.8)
	await _esperar(1.3)
	for cada in _concursantes:
		if cada.fuera():
			continue
		cada.jugador.ocupar()
		# A la cámara, que mira desde el sur.
		cada.jugador.mirar_hacia(cada.sitio() + Vector3.BACK)
		if cada.datos.bando == _marcador.gana():
			cada.cabeceo.empezar()
		else:
			cada.jugador.cansar()
	if _partida.en_solitario():
		if es_record:
			_fiesta.play()
		_final.abrir_en_solitario(_concursantes[0].datos, _lleva, antes, es_record)
		return
	_fiesta.play()
	_ver_a_los_que_ganan()
	_final.abrir(_marcador, _partida.bandos(), _partida.todos(), _partida.por_equipos())


## Por encima del cartel con el resultado.
func _ver_a_los_que_ganan() -> void:
	var ganan: Array[Node3D] = []
	for cada in _concursantes:
		if cada.datos.bando == _marcador.gana() and not cada.fuera():
			ganan.append(cada.jugador)
	_camara.hueco_abajo = 0.52
	_camara.seguir(ganan)


## En grande, en medio de la pantalla. Sin segundos se queda hasta el siguiente.
func _avisar(que: String, segundos := 0.0) -> void:
	_aviso.text = que
	_aviso.show()
	_aviso.modulate.a = 1.0
	_aviso.pivot_offset = _aviso.size / 2.0
	_aviso.scale = Vector2.ONE * 0.5
	var paso := create_tween()
	paso.tween_property(_aviso, ^"scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if segundos > 0.0:
		paso.tween_interval(maxf(segundos - 0.5, 0.0))
		paso.tween_property(_aviso, ^"modulate:a", 0.0, 0.22)


## Una línea pequeña debajo del marcador, sin parar el juego.
func _contar_noticia(que: String) -> void:
	_noticia.text = que
	if _paso_de_la_noticia:
		_paso_de_la_noticia.kill()
	_noticia.modulate.a = 1.0
	_paso_de_la_noticia = create_tween()
	_paso_de_la_noticia.tween_interval(1.8)
	_paso_de_la_noticia.tween_property(_noticia, ^"modulate:a", 0.0, 0.4)


## Con el juego en pausa no corre, y si dejan la partida a medias no llega a acabar.
func _esperar(segundos: float) -> void:
	var paso := create_tween()
	paso.tween_interval(segundos)
	await paso.finished


func _dejarlo() -> void:
	_menu.cerrar()
	acabado.emit(Despues.CAMBIAR)


## Al volver del menú, por si han cambiado los controles.
func _poner_controles() -> void:
	if not is_inside_tree():
		return
	for cada in _concursantes:
		if cada.datos.es_persona():
			cada.datos.aparato.aplicar()


func _al_conectar_o_desconectar(mando: int, conectado: bool) -> void:
	if not conectado and _concursantes.any(func(c: Concursante) -> bool: return c.datos.es_persona() and c.datos.aparato.mando == mando):
		_pausa.parar()
