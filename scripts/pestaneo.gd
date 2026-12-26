class_name Pestaneo
extends Node
## Cierra y abre los ojos de vez en cuando, con una espera al azar entre un pestañeo y el siguiente.

@export var cabeza: MeshInstance3D
## Espera mínima y máxima, en segundos, con los ojos abiertos.
@export var espera := Vector2(2, 5)
@export_range(0.01, 1.0, 0.01, "suffix:s") var al_cerrar := 0.07
@export_range(0.0, 1.0, 0.01, "suffix:s") var cerrados := 0.05
@export_range(0.01, 1.0, 0.01, "suffix:s") var al_abrir := 0.13

var _tween: Tween


func _ready() -> void:
	_pestanear()


## Con los ojos cerrados hasta que se despierte, sin la rayita que se ve al pestañear.
func dormir() -> void:
	_tween.kill()
	_despegar_los_ojos(0.0)


## Abre los ojos poco a poco y vuelve a pestañear.
func despertar(segundos: float) -> void:
	_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_despegar_los_ojos, 0.0, 1.0, segundos)
	_tween.finished.connect(_pestanear)


func _pestanear() -> void:
	_tween = create_tween()
	_tween.tween_interval(randf_range(espera.x, espera.y))
	_tween.tween_method(_abrir_ojos, 1.0, 0.0, al_cerrar)
	_tween.tween_interval(cerrados)
	_tween.tween_method(_abrir_ojos, 0.0, 1.0, al_abrir)
	_tween.finished.connect(_pestanear)


func _despegar_los_ojos(cuanto: float) -> void:
	_abrir_ojos(cuanto)
	cabeza.set_instance_shader_parameter(&"rendija", cuanto)


## 1 es abiertos del todo y 0, cerrados.
func _abrir_ojos(cuanto: float) -> void:
	cabeza.set_instance_shader_parameter(&"abierto", cuanto)
