class_name Casilla
extends Control
## Un cuadrado del inventario: la imagen de un objeto, cuántos se llevan si hay más de uno y, debajo, su nombre.

@onready var _imagen: TextureRect = %Imagen
@onready var _cuantos: Label = %Cuantos
@onready var _nombre: Label = %Nombre


func mostrar(objeto: Objeto, cuantos: int) -> void:
	_imagen.texture = objeto.imagen
	_nombre.text = objeto.nombre
	_cuantos.text = "×%d" % cuantos
	_cuantos.visible = cuantos > 1
