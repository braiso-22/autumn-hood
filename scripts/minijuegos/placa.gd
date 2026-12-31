class_name Placa
extends StaticBody3D
## Un trozo de la pista de hielo. Aguanta hasta que se agrieta: entonces tiembla un rato y se hunde, con lo que tenga encima.

enum Estado { ENTERA, AGRIETADA, HUNDIDA }

const GRIETA := &"grieta"
## Lo que tiembla justo antes de hundirse, en metros.
const TEMBLOR := 0.03
## Hasta dónde baja, ya debajo del agua.
const FONDO := 1.6
const CHOQUE_DE_GROSOR := 1.0

var centro := Vector2.ZERO
var estado := Estado.ENTERA

## Alrededor del centro.
var _contorno := PackedVector2Array()
var _radio := 0.0
var _pintura: Material
## Lo que le esté pasando: agrietarse o hundirse.
var _paso: Tween
var _choque := CollisionShape3D.new()
var _malla := MeshInstance3D.new()
var _agrieta := AudioStreamPlayer3D.new()


func preparar(donde: Vector2, contorno: PackedVector2Array, grosor: float, pintura: Material, crujido: AudioStream) -> void:
	centro = donde
	_contorno = contorno
	position = Vector3(donde.x, 0.0, donde.y)
	for punto in contorno:
		_radio = maxf(_radio, punto.length())
	_malla.mesh = Prisma.malla(contorno, grosor, 0.035)
	_pintura = pintura
	_malla.material_override = pintura
	add_child(_malla)
	var esquinas := PackedVector3Array()
	for punto in contorno:
		esquinas.append(Vector3(punto.x, 0.0, punto.y))
		esquinas.append(Vector3(punto.x, -CHOQUE_DE_GROSOR, punto.y))
	var forma := ConvexPolygonShape3D.new()
	forma.points = esquinas
	_choque.shape = forma
	add_child(_choque)
	_agrieta.stream = crujido
	_agrieta.unit_size = 14.0
	_agrieta.bus = &"Golpes"
	add_child(_agrieta)


## Está ahí encima. Hundida ya no está en ningún sitio.
func contiene(punto: Vector2) -> bool:
	var dentro := punto - centro
	return estado != Estado.HUNDIDA and dentro.length_squared() <= _radio * _radio and Geometry2D.is_point_in_polygon(dentro, _contorno)


func agrietar(aviso: float) -> void:
	if estado != Estado.ENTERA:
		return
	estado = Estado.AGRIETADA
	_agrieta.pitch_scale = randf_range(0.85, 1.2)
	_agrieta.play()
	var pintura: ShaderMaterial = _pintura.duplicate()
	_malla.material_override = pintura
	_paso = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_paso.tween_method(func(cuanto: float) -> void: pintura.set_shader_parameter(GRIETA, cuanto), 0.35, 1.0, aviso)
	_paso.parallel().tween_method(_temblar, 0.0, 1.0, aviso)
	_paso.tween_callback(_hundirse)


## Vuelve a estar entera y en su sitio.
func reflotar() -> void:
	if _paso:
		_paso.kill()
	estado = Estado.ENTERA
	_malla.material_override = _pintura
	_malla.position = Vector3.ZERO
	_malla.rotation = Vector3.ZERO
	_malla.show()
	_choque.disabled = false


func _temblar(cuanto: float) -> void:
	var fuerza := TEMBLOR * cuanto * cuanto
	_malla.position = Vector3(randf_range(-fuerza, fuerza), -0.05 * cuanto, randf_range(-fuerza, fuerza))


func _hundirse() -> void:
	estado = Estado.HUNDIDA
	_choque.disabled = true
	_paso = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	_paso.tween_property(_malla, ^"position:y", -FONDO, 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_paso.tween_property(_malla, ^"rotation", Vector3(randf_range(-0.5, 0.5), 0.0, randf_range(-0.5, 0.5)), 1.3)
	_paso.chain().tween_callback(_malla.hide)
