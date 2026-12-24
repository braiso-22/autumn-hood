class_name ListaDeVolumenes
extends Control
## Los volúmenes, uno por categoría de sonidos. Las filas están puestas en la escena.

signal cerrada

@onready var _filas: Container = %Filas
@onready var _de_serie: Button = %DeSerie
@onready var _volver: Button = %Volver


func _ready() -> void:
	_de_serie.pressed.connect(Volumenes.restaurar)
	_volver.pressed.connect(cerrada.emit)


func abrir() -> void:
	show()
	(_filas.get_child(0) as FilaDeVolumen).elegir()
