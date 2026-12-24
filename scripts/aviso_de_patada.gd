class_name AvisoDePatada
extends Control
## Enseña a dar patadas: pone la tecla al lado de algo golpeable cuando el personaje se acerca.
## Tras unas cuantas patadas que le den, se va para siempre.

## Ya se ha ido del todo.
signal aprendido

@export var camara: Camera3D
@export var jugador: Jugador
@export var objetivo: Golpeable
## A qué distancia del personaje sale la tecla.
@export_range(0.1, 20.0, 0.1, "suffix:m") var distancia := 2.0
## Las patadas que tienen que darle para que el aviso no vuelva.
@export_range(1, 10) var veces := 3
## Hueco entre el centro del objetivo y la tecla.
@export_range(0.0, 2.0, 0.01, "suffix:m") var separacion := 0.32
## Lo que tarda en aparecer o en irse.
@export_range(0.01, 2.0, 0.01, "suffix:s") var transicion := 0.2

var _dadas := 0
var _abierto := 0.0


func _ready() -> void:
	objetivo.golpeado.connect(_al_golpear)


func _process(delta: float) -> void:
	_abierto = move_toward(_abierto, 1.0 if _toca_mostrarlo() else 0.0, delta / transicion)
	if _aprendido() and is_zero_approx(_abierto):
		aprendido.emit()
		queue_free()
		return
	visible = _abierto > 0.0
	if not visible:
		return
	modulate.a = _abierto
	scale = Vector2.ONE * lerpf(0.4, 1.0, ease(_abierto, 0.4))
	position = camara.unproject_position(_sitio())


func _toca_mostrarlo() -> bool:
	return (
			not _aprendido()
			and not jugador.ocupado()
			and not camara.is_position_behind(_sitio())
			and jugador.global_position.distance_to(objetivo.global_position) <= distancia
	)


func _aprendido() -> bool:
	return _dadas >= veces


## A la derecha del objetivo, según se ve en pantalla.
func _sitio() -> Vector3:
	return objetivo.global_position + camara.global_basis.x * separacion


func _al_golpear(_impulso: Vector3, _fuerte: bool) -> void:
	_dadas += 1
