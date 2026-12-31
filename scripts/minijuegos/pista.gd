class_name Pista
extends Node3D
## El hielo sobre el que se juega: placas que encajan entre sí, flotando en el agua. Se rompe del borde hacia dentro. Cada una sale distinta.

## Lo que ocupa: media anchura y medio fondo.
@export var medidas := Vector2(7.5, 5.0)
## De una placa, del centro a una esquina.
@export_range(0.3, 3.0, 0.05, "suffix:m") var radio := 0.95
## Lo que se mueve cada esquina, para que no parezcan hexágonos.
@export_range(0.0, 0.5, 0.01, "suffix:m") var desorden := 0.24
@export_range(0.05, 1.0, 0.01, "suffix:m") var grosor := 0.42
## Lo que se agrieta antes de hundirse.
@export_range(0.2, 10.0, 0.1, "suffix:s") var aviso := 2.0
@export var pintura: ShaderMaterial
@export var crujido: AudioStream

## Cada cuánto se mira al buscar el agua, en metros, y en cuántas direcciones.
const PASO := 0.4
const DIRECCIONES := 16

var _placas: Array[Placa] = []


func _ready() -> void:
	_helar()


## La que hay ahí, aunque se esté agrietando. Null si es agua.
func placa_en(punto: Vector2) -> Placa:
	for placa in _placas:
		if placa.contiene(punto):
			return placa
	return null


func hay_hielo(punto: Vector2) -> bool:
	return placa_en(punto) != null


## Hay hielo y no se está agrietando.
func aguanta(punto: Vector2) -> bool:
	var placa := placa_en(punto)
	return placa != null and placa.estado == Placa.Estado.ENTERA


func enteras() -> Array[Placa]:
	return _placas.filter(func(p: Placa) -> bool: return p.estado == Placa.Estado.ENTERA)


## Lo que queda sin agrietar, de 0 a 1.
func queda() -> float:
	return float(enteras().size()) / _placas.size()


## Encima de una placa entera. En el centro si ya no hay.
func sitio_al_azar() -> Vector2:
	var donde := enteras()
	if donde.is_empty():
		return Vector2.ZERO
	return (donde.pick_random() as Placa).centro + Vector2.from_angle(randf() * TAU) * randf() * radio * 0.5


## El centro de una placa entera. Si no queda ninguna, reflota la de en medio.
func sitio_seguro() -> Vector2:
	var donde := enteras()
	if donde.is_empty():
		donde = _placas
	var elegida := donde[0]
	for placa in donde:
		if _lejania(placa) < _lejania(elegida):
			elegida = placa
	if elegida.estado != Placa.Estado.ENTERA:
		elegida.reflotar()
	return elegida.centro


func agua_mas_cercana(punto: Vector2) -> Vector2:
	var lejos := PASO
	while lejos < medidas.x * 2.0:
		for i in DIRECCIONES:
			var alli := punto + Vector2.from_angle(TAU * i / DIRECCIONES) * lejos
			if not hay_hielo(alli):
				return alli
		lejos += PASO
	return punto


## Tantas a la vez, juntas: la que quede más afuera y las que tenga al lado, también de fuera hacia dentro.
func agrietar(cuantas: int) -> void:
	var quedan := enteras()
	if quedan.is_empty():
		return
	var primera := quedan[0]
	var mas_fuera := -INF
	for placa in quedan:
		var fuera := _lejania(placa) + randf() * 0.25
		if fuera > mas_fuera:
			mas_fuera = fuera
			primera = placa
	quedan.sort_custom(func(a: Placa, b: Placa) -> bool: return _va_antes(a, primera) < _va_antes(b, primera))
	for placa in quedan.slice(0, cuantas):
		placa.agrietar(aviso * randf_range(0.9, 1.15))


func _va_antes(placa: Placa, primera: Placa) -> float:
	return placa.centro.distance_to(primera.centro) / radio - _lejania(placa) * 2.0


## 0 en el centro y 1 en el borde.
func _lejania(placa: Placa) -> float:
	return (placa.centro / medidas).length()


## Una rejilla de hexágonos con las esquinas movidas: las que comparten dos placas se mueven igual, y por eso encajan.
func _helar() -> void:
	var azar := RandomNumberGenerator.new()
	azar.randomize()
	var movidas: Dictionary[Vector2i, Vector2] = {}
	var ancho := radio * sqrt(3.0)
	var descentrada := Vector2(azar.randf_range(-0.5, 0.5) * ancho, azar.randf_range(-0.5, 0.5) * radio)
	var filas := ceili(medidas.y / (radio * 1.5)) + 1
	var columnas := ceili(medidas.x / ancho) + 1
	for fila in range(-filas, filas + 1):
		for columna in range(-columnas, columnas + 1):
			var medio := Vector2((columna + (0.5 if posmod(fila, 2) == 1 else 0.0)) * ancho, fila * radio * 1.5)
			if ((medio + descentrada) / medidas).length() > 1.0:
				continue
			var esquinas := PackedVector2Array()
			for i in 6:
				var esquina := medio + Vector2.from_angle(PI / 6.0 + TAU * i / 6.0) * radio
				var cual := Vector2i((esquina / Vector2(ancho / 2.0, radio / 2.0)).round())
				if not movidas.has(cual):
					movidas[cual] = Vector2.from_angle(azar.randf() * TAU) * azar.randf() * desorden
				esquinas.append(esquina + movidas[cual] - medio)
			_poner(medio + descentrada, esquinas)


func _poner(donde: Vector2, contorno: PackedVector2Array) -> void:
	var placa := Placa.new()
	placa.preparar(donde, contorno, grosor, pintura, crujido)
	add_child(placa)
	_placas.append(placa)
