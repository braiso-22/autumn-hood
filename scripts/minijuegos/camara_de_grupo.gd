class_name CamaraDeGrupo
extends Camera3D
## Mira siempre hacia el mismo lado, y se acerca o se aleja para que quepan todos los que juegan.

@export_range(10.0, 89.0, 0.5, "radians_as_degrees") var inclinacion := deg_to_rad(46.0)
## Lo que deja libre alrededor de cada uno.
@export_range(0.0, 10.0, 0.1, "suffix:m") var margen := 2.0
## La altura que tiene que caber, con el nombre encima.
@export_range(0.0, 5.0, 0.1, "suffix:m") var altura := 2.2
## Lo más cerca que se pone.
@export_range(1.0, 60.0, 0.5, "suffix:m") var minimo := 17.0
## Lo rápido que se coloca.
@export_range(0.1, 20.0, 0.1) var suavidad := 2.6
## La parte de la pantalla que ocupa el marcador, por arriba.
@export_range(0.0, 0.4, 0.01) var hueco_arriba := 0.1
@export_range(0.0, 1.0, 0.01, "suffix:m") var temblor := 0.22
@export_range(0.05, 2.0, 0.05, "suffix:s") var dura_el_temblor := 0.35

## La parte de la pantalla que tapa algo por abajo: lo que se mira queda por encima.
var hueco_abajo := 0.0

var _objetivos: Array[Node3D] = []
var _general := Rect2(-12, -7, 24, 14)
## Dónde está sin contar el temblor.
var _sitio := Vector3.ZERO
var _tiembla := 0.0


func _ready() -> void:
	rotation = Vector3(-inclinacion, 0.0, 0.0)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	ver_todo(_general)


## El campo entero, sin seguir a nadie.
func ver_todo(zona: Rect2) -> void:
	_general = zona
	_objetivos = []
	hueco_abajo = 0.0
	_sitio = _donde()
	global_position = _sitio


## Sigue a esos.
func seguir(quienes: Array[Node3D]) -> void:
	_objetivos = quienes


func temblar(fuerza: float) -> void:
	_tiembla = maxf(_tiembla, fuerza)


func _process(delta: float) -> void:
	_sitio = _sitio.lerp(_donde(), 1.0 - exp(-suavidad * delta))
	_tiembla = move_toward(_tiembla, 0.0, delta / dura_el_temblor)
	var cuanto := temblor * _tiembla * _tiembla
	global_position = _sitio + basis * Vector3(randf_range(-cuanto, cuanto), randf_range(-cuanto, cuanto), 0.0)


## Desde dónde caben todos los puntos. Cada uno cabe si está dentro de los cuatro planos de la vista: el que más aprieta de cada lado dice
## a qué distancia hay que ponerse.
func _donde() -> Vector3:
	var alto := tan(deg_to_rad(fov) / 2.0)
	var alto_arriba := alto * (1.0 - 2.0 * hueco_arriba)
	var alto_abajo := alto * (1.0 - 2.0 * hueco_abajo)
	var tamano := get_viewport().get_visible_rect().size
	var ancho := alto * tamano.x / tamano.y
	var derecha := -INF
	var izquierda := INF
	var arriba := -INF
	var abajo := INF
	var delante := -INF
	for punto in _puntos():
		var visto := punto * basis
		derecha = maxf(derecha, visto.x + visto.z * ancho)
		izquierda = minf(izquierda, visto.x - visto.z * ancho)
		arriba = maxf(arriba, visto.y + visto.z * alto_arriba)
		abajo = minf(abajo, visto.y - visto.z * alto_abajo)
		delante = maxf(delante, visto.z)
	var lejos := maxf((derecha - izquierda) / (2.0 * ancho), (arriba - abajo) / (alto_arriba + alto_abajo))
	lejos = maxf(lejos, delante + minimo)
	# En medio de lo que sobra a cada lado.
	var centro := ((arriba - lejos * alto_arriba) + (abajo + lejos * alto_abajo)) / 2.0
	return basis * Vector3((derecha + izquierda) / 2.0, centro, lejos)


func _puntos() -> PackedVector3Array:
	var puntos := PackedVector3Array()
	if _objetivos.is_empty():
		for esquina: Vector2 in [_general.position, _general.end, Vector2(_general.position.x, _general.end.y), Vector2(_general.end.x, _general.position.y)]:
			puntos.append(Vector3(esquina.x, 0.0, esquina.y))
		return puntos
	for nodo in _objetivos:
		if not is_instance_valid(nodo):
			continue
		var pies := nodo.get_global_transform_interpolated().origin
		pies.y = 0.0
		puntos.append_array([
			pies + Vector3(margen, 0.0, 0.0), pies - Vector3(margen, 0.0, 0.0), pies + Vector3(0.0, 0.0, margen * 0.6),
			pies - Vector3(0.0, 0.0, margen * 0.6), pies + Vector3.UP * altura,
		])
	return puntos
