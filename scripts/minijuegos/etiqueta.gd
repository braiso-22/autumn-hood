class_name Etiqueta
extends Control
## El nombre de un personaje y el distintivo de su bando, encima de él, y una barra con el aguante que le queda. Aquí no vale el círculo de la
## historia: es azul y se confundiría con el distintivo de un equipo.

const TINTA := Color.WHITE
const BORDE := Color(0.08, 0.06, 0.12, 0.95)

@export_range(0.0, 5.0, 0.05, "suffix:m") var altura := 1.85
@export_range(8, 64, 1, "suffix:px") var letra := 19
@export_range(4.0, 40.0, 0.5, "suffix:px") var radio := 9.0
@export_range(0.0, 40.0, 0.5, "suffix:px") var separacion := 7.0
@export var hoja: Texture2D
@export_range(4.0, 60.0, 0.5, "suffix:px") var tamano_hoja := 20.0
@export var barra := Vector2(46.0, 5.0)
@export var barra_normal := Color("fff3d6")
@export var barra_cansado := Color("9a9fab")

var concursante: Concursante
var camara: Camera3D


func _process(_delta: float) -> void:
	visible = not concursante.fuera()
	# Con la posición suavizada, como el círculo de aguante, o temblaría.
	var pies := concursante.jugador.get_global_transform_interpolated().origin
	position = camara.unproject_position(pies + Vector3.UP * altura).round()
	queue_redraw()
	modulate.a = 0.45 if concursante.a_salvo() else 1.0


func _draw() -> void:
	var fuente := get_theme_default_font()
	var nombre := concursante.datos.nombre
	var ancho := fuente.get_string_size(nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, letra).x
	var izquierda := -(ancho + separacion + radio * 2.0) / 2.0
	draw_string_outline(fuente, Vector2(izquierda, 0.0), nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, 7, BORDE)
	draw_string(fuente, Vector2(izquierda, 0.0), nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, TINTA)
	Emblema.dibujar(self, Vector2(izquierda + ancho + separacion + radio, -letra * 0.36), radio, concursante.datos.distintivo)
	_dibujar_vidas(concursante.vidas)
	_dibujar_aguante(concursante.jugador.aguante)


## Encima del nombre, una hoja por vida, como las de la historia.
func _dibujar_vidas(cuantas: int) -> void:
	for i in cuantas:
		var sitio := Vector2((i - cuantas / 2.0) * tamano_hoja, -letra - tamano_hoja - 1.0)
		draw_texture_rect(hoja, Rect2(sitio, Vector2.ONE * tamano_hoja), false)


## Llena no se ve.
func _dibujar_aguante(aguante: Aguante) -> void:
	if aguante.queda() >= 1.0:
		return
	var donde := Rect2(Vector2(-barra.x / 2.0, 7.0), barra)
	draw_rect(donde.grow(2.0), BORDE)
	draw_rect(Rect2(donde.position, Vector2(barra.x * aguante.queda(), barra.y)), barra_cansado if aguante.cansado() else barra_normal)
