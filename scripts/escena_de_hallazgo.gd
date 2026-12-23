class_name EscenaDeHallazgo
extends Control
## Oscurece el juego y enseña en grande lo que se acaba de encontrar, con rayos de luz detrás y su música.
## Lo que se lee va en el cuadro de diálogo de siempre; al cerrarlo, todo se desvanece.

@export var cuadro: CuadroDeDialogo
@export_range(0.01, 3.0, 0.01, "suffix:s") var entrada := 0.55
@export_range(0.01, 3.0, 0.01, "suffix:s") var salida := 0.3

@onready var _imagen: TextureRect = %Imagen
@onready var _rayos: Control = %Rayos
@onready var _musica: AudioStreamPlayer = %Musica


func _ready() -> void:
	hide()


func mostrar(objeto: Objeto) -> void:
	_imagen.texture = objeto.imagen
	_musica.play()
	_entrar()
	cuadro.abrir(objeto.hallazgo)
	await cuadro.cerrado
	_salir()


func _entrar() -> void:
	show()
	modulate.a = 0.0
	_imagen.pivot_offset = _imagen.size / 2.0
	_imagen.scale = Vector2.ONE * 0.55
	_imagen.rotation = -0.22
	_rayos.modulate.a = 0.0
	var paso := create_tween().set_parallel()
	paso.tween_property(self, ^"modulate:a", 1.0, entrada * 0.6)
	paso.tween_property(_imagen, ^"scale", Vector2.ONE, entrada).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.tween_property(_imagen, ^"rotation", 0.0, entrada).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	paso.tween_property(_rayos, ^"modulate:a", 1.0, entrada).set_delay(entrada * 0.5)


func _salir() -> void:
	var paso := create_tween()
	paso.tween_property(self, ^"modulate:a", 0.0, salida)
	paso.tween_callback(hide)
