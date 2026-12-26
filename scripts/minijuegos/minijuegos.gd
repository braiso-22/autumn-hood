class_name Minijuegos
extends Node3D
## La escena de los minijuegos: se prepara la partida con el campo de fondo, se juega, y otra vez. No comparte nada con la historia.

@export var encuentro: PackedScene
## En el orden de Partida.Cual.
@export var juegos: Array[PackedScene] = []
@export_range(0.1, 5.0, 0.1, "suffix:s") var al_irse := 0.5

var _juego: Juego
var _partido: Encuentro

@onready var _camara: CamaraDeGrupo = $Camara
@onready var _preparacion: Preparacion = %Preparacion


func _ready() -> void:
	_preparacion.elegida.connect(func() -> void: Viaje.a_oscuras(al_irse, _jugar))
	_preparacion.cambia_de_juego.connect(_poner_campo)
	_preparacion.se_van.connect(_volver_al_menu)
	_preparar()


func _preparar() -> void:
	_quitar_partido()
	_poner_campo()
	_preparacion.abrir()


## Siempre uno nuevo, sin nada de la partida anterior.
func _poner_campo() -> void:
	if _juego:
		remove_child(_juego)
		_juego.queue_free()
	_juego = juegos[_preparacion.partida.cual].instantiate()
	add_child(_juego)
	_camara.ver_todo(_juego.vista_general)


func _jugar() -> void:
	_quitar_partido()
	_poner_campo()
	_preparacion.hide()
	_partido = encuentro.instantiate()
	add_child(_partido)
	_partido.acabado.connect(_al_acabar)
	_partido.preparar(_juego, _preparacion.partida, _camara)
	_partido.empezar()


func _al_acabar(que: Encuentro.Despues) -> void:
	match que:
		Encuentro.Despues.REVANCHA:
			Viaje.a_oscuras(al_irse, _jugar)
		Encuentro.Despues.CAMBIAR:
			Viaje.a_oscuras(al_irse, _preparar)
		Encuentro.Despues.AL_MENU:
			_volver_al_menu()


func _quitar_partido() -> void:
	if _partido:
		remove_child(_partido)
		_partido.queue_free()
		_partido = null


func _volver_al_menu() -> void:
	Viaje.empezar_en(ProjectSettings.get_setting("application/run/main_scene"), al_irse)
