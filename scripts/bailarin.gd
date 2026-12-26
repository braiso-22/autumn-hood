class_name Bailarin
extends Node3D
## Bicho escondido entre las piedras: cuando lo llaman salta encima, grita, baila un rato y se vuelve a esconder.
## Si le patean la piedra, solo asoma las pinzas un momento, sin hacer ruido.

## Ha caído encima de la piedra.
signal aparece
## Empieza la música.
signal baila
## Deja de bailar y se esconde.
signal se_va

const SALIR := &"salir"
const ASOMAR := &"asomar"
const BAILE := &"baile"
const ESCONDER := &"esconder"

@export var animacion: AnimationPlayer
@export var grito: AudioStreamPlayer3D
@export var musica: AudioStreamPlayer3D
## Lo que tarda en caer encima de la piedra, que es cuando grita. Es el de la animación, en fuentes/bailarin/bailarin.py.
@export_range(0.0, 3.0, 0.01, "suffix:s") var caida := 0.6
## Lo que baila. La música dura lo mismo: 16 golpes.
@export_range(0.5, 60.0, 0.01, "suffix:s") var baile := 7.47

var _asomado := false


func _ready() -> void:
	hide()


## Si ya está fuera, sigue a lo suyo.
func asomarse() -> void:
	if visible:
		return
	_asomado = true
	show()
	animacion.play(ASOMAR)
	await animacion.animation_finished
	# Si mientras tanto lo han llamado, ya no le toca esconderse.
	if _asomado:
		_asomado = false
		hide()


## Si ya está bailando, sigue a lo suyo.
func salir() -> void:
	if visible and not _asomado:
		return
	_asomado = false
	show()
	animacion.play(SALIR)
	await _esperar(caida)
	grito.play()
	aparece.emit()
	await animacion.animation_finished
	animacion.play(BAILE, 0.1)
	musica.play()
	baila.emit()
	await _esperar(baile)
	se_va.emit()
	animacion.play(ESCONDER, 0.1)
	await animacion.animation_finished
	hide()


## Con el juego en pausa no corre.
func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, false).timeout
