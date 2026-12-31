class_name Atardecer
extends Node
## Lleva el exterior del atardecer a la noche con un solo número. Con cero deja puesta la noche de siempre, sin tocarla.

## La noche de la zona. Lo que se mezcla es una copia, porque el recurso es de todas las zonas.
@export var entorno: WorldEnvironment
@export var atardecer: Environment
@export var sol: DirectionalLight3D
@export var luna: DirectionalLight3D
## 1 es el atardecer y 0, la noche.
@export_range(0.0, 1.0, 0.01) var cuanto := 0.0:
	set(valor):
		cuanto = valor
		if is_node_ready():
			_mezclar()

const DEL_ENTORNO: Array[StringName] = [&"ambient_light_color", &"ambient_light_energy", &"fog_light_color"]
const DEL_CIELO: Array[StringName] = [&"sky_top_color", &"sky_horizon_color", &"ground_bottom_color", &"ground_horizon_color"]
## Por debajo de esto ya no da el sol, y por encima de lo otro todavía no da la luna: así casi no coinciden sus sombras.
const SE_PONE := 0.25
const SALE_LA_LUNA := 0.5

@onready var _noche := entorno.environment
@onready var _mezcla: Environment = _noche.duplicate(true)
# Se leen aquí porque en la web llegan ya bajadas.
@onready var _energia_del_sol := sol.light_energy
@onready var _energia_de_la_luna := luna.light_energy


func _ready() -> void:
	# El cielo cambia en cada fotograma, y sus reflejos se rehacen con él.
	_mezcla.sky.radiance_size = Sky.RADIANCE_SIZE_32
	_mezclar()


func _mezclar() -> void:
	entorno.environment = _noche if is_zero_approx(cuanto) else _mezcla
	_poner(DEL_ENTORNO, _mezcla, _noche, atardecer)
	_poner(DEL_CIELO, _mezcla.sky.sky_material, _noche.sky.sky_material, atardecer.sky.sky_material)
	_dar_luz(sol, _energia_del_sol * smoothstep(SE_PONE, 1.0, cuanto))
	_dar_luz(luna, _energia_de_la_luna * (1.0 - smoothstep(0.0, SALE_LA_LUNA, cuanto)))


func _poner(que: Array[StringName], donde: Resource, de_noche: Resource, de_tarde: Resource) -> void:
	for cada in que:
		donde.set(cada, lerp(de_noche.get(cada), de_tarde.get(cada), cuanto))


func _dar_luz(luz: DirectionalLight3D, energia: float) -> void:
	luz.light_energy = energia
	luz.visible = energia > 0.0
