class_name ProyectilConDueno
extends Node
## De quién es una bomba o una bola de nieve: del último que la ha pateado. Mientras vaya deprisa lleva su distintivo, y si le da a un rival suyo,
## se rompe. Lo demás, cómo cae, rueda y se rompe, es cosa del proyectil.

## Le ha dado a un rival. El rumbo es por el suelo, hacia donde iba.
signal alcanza(victima: Concursante, autor: Concursante, rumbo: Vector3)

@export var proyectil: Proyectil
## Vacía si no explota sola.
@export var cuenta_atras: CuentaAtras
## Encima de ella, mirando siempre a la cámara.
@export var distintivo: MeshInstance3D
@export var luz: OmniLight3D
## Más despacio que esto ya no es de nadie y no se rompe.
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var rapidez_minima := 2.0
@export_range(0.0, 3.0, 0.05, "suffix:m") var altura_del_distintivo := 0.75

var _autor: Concursante
## La de antes del choque: cuando avisa, ya ha rebotado.
var _velocidad := Vector3.ZERO


func _ready() -> void:
	proyectil.body_entered.connect(_al_chocar)
	distintivo.top_level = true
	_soltarla()


## Recién pateada. Se avisa antes de que coja velocidad.
func poner(autor: Concursante) -> void:
	_autor = autor
	_velocidad = Vector3.ZERO
	distintivo.mesh = autor.datos.distintivo.malla(0.24)
	var pintura := autor.datos.distintivo.pintura()
	pintura.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pintura.no_depth_test = true
	distintivo.material_override = pintura
	distintivo.show()
	luz.light_color = autor.datos.distintivo.color
	luz.show()


func sitio() -> Vector3:
	return proyectil.global_position


func velocidad() -> Vector3:
	return proyectil.linear_velocity


## En el suelo y sin romperse: se puede patear.
func lista() -> bool:
	return proyectil.en_el_suelo()


## Donde está, o donde va a caer.
func cae_en() -> Vector3:
	return proyectil.sombra.global_position if proyectil.cayendo() else sitio()


## Cayendo o en el suelo, sin haberse roto.
func viva() -> bool:
	return proyectil.cayendo() or lista()


## Hasta dónde empuja si explota sola.
func radio() -> float:
	return cuenta_atras.radio if cuenta_atras else 0.0


## Está avisando de que va a explotar.
func a_punto() -> bool:
	return cuenta_atras != null and cuenta_atras.a_punto()


func peligrosa_para(quien: Concursante) -> bool:
	return _autor != null and lista() and _autor.es_rival(quien)


func _physics_process(_delta: float) -> void:
	if _autor == null:
		return
	# En el paso de la patada aún no se mueve.
	var antes := _velocidad
	_velocidad = proyectil.linear_velocity
	if antes.length() >= rapidez_minima and _velocidad.length() < rapidez_minima or not lista():
		_soltarla()


func _process(_delta: float) -> void:
	if distintivo.visible:
		distintivo.global_position = proyectil.get_global_transform_interpolated().origin + Vector3.UP * altura_del_distintivo


func _soltarla() -> void:
	_autor = null
	distintivo.hide()
	luz.hide()


func _al_chocar(con: Node) -> void:
	if _autor == null or _velocidad.length() < rapidez_minima or not lista():
		return
	var victima := Concursante.de(con)
	if victima == null or not victima.es_rival(_autor) or victima.a_salvo():
		return
	var autor := _autor
	var rumbo := Vector3(_velocidad.x, 0.0, _velocidad.z).normalized()
	_soltarla()
	proyectil.romper.call_deferred()
	alcanza.emit(victima, autor, rumbo)
