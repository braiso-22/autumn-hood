class_name CirculoDeAguante
extends ColorRect
## Círculo junto al personaje con el aguante que le queda. Se pone gris mientras está cansado
## y se esconde cuando está lleno.

@export var camara: Camera3D
@export var jugador: Jugador
## Altura del personaje junto a la que se dibuja.
@export_range(0.0, 5.0, 0.05, "suffix:m") var altura := 1.43
## Cuánto se aparta de él hacia la derecha de la pantalla. En metros, para que con el zoom no le caiga encima.
@export_range(0.0, 3.0, 0.01, "suffix:m") var separacion := 0.47
## Lo que tarda en aparecer o en esconderse.
@export_range(0.01, 2.0, 0.01, "suffix:s") var fundido := 0.2
@export var color_normal := Color("4fb3ff")
@export var color_cansado := Color("a3a9b4")
## Lo que se ve donde ya no queda aguante.
@export var fondo_normal := Color("0d122999")
@export var fondo_cansado := Color("4a4f5acc")


func _ready() -> void:
	modulate.a = 0.0


func _process(delta: float) -> void:
	modulate.a = move_toward(modulate.a, 0.0 if jugador.aguante.queda() >= 1.0 else 1.0, delta / fundido)
	# La cámara proyecta desde su posición suavizada: hay que usar también la del jugador o el círculo temblaría.
	var pies := jugador.get_global_transform_interpolated().origin
	var punto := camara.unproject_position(pies + Vector3.UP * altura + camara.global_basis.x * separacion)
	position = punto - size / 2.0
	var cansado := jugador.aguante.cansado()
	var pintura: ShaderMaterial = material
	pintura.set_shader_parameter(&"queda", jugador.aguante.queda())
	pintura.set_shader_parameter(&"tinta", color_cansado if cansado else color_normal)
	pintura.set_shader_parameter(&"fondo", fondo_cansado if cansado else fondo_normal)
