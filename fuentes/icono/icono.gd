extends SceneTree
## Dibuja el icono del juego, icon.png: el castañito de verdad sobre una noche con luna. Hay que repetirlo si cambia el modelo.
## Godot --path . --script fuentes/icono/icono.gd

const LADO := 1024
const SALIDA := "res://icon.png"
const FONDO := """<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<defs>
<linearGradient id="cielo" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#141a4a"/><stop offset="1" stop-color="#3b4f94"/></linearGradient>
<radialGradient id="halo"><stop offset="0.45" stop-color="#ffe7b0" stop-opacity="0.55"/><stop offset="1" stop-color="#ffe7b0" stop-opacity="0"/></radialGradient>
<linearGradient id="hierba" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2f6b57"/><stop offset="1" stop-color="#173d3c"/></linearGradient>
<radialGradient id="sombra"><stop offset="0" stop-color="#061a1c" stop-opacity="0.75"/><stop offset="1" stop-color="#061a1c" stop-opacity="0"/></radialGradient>
<clipPath id="marco"><rect width="1024" height="1024" rx="228"/></clipPath>
</defs>
<g clip-path="url(#marco)">
<rect width="1024" height="1024" fill="url(#cielo)"/>
<circle cx="560" cy="430" r="520" fill="url(#halo)"/>
<circle cx="560" cy="430" r="345" fill="#ffe9bd"/>
<path d="M0 742C180 672 380 660 560 676s330 30 464-14V1024H0z" fill="url(#hierba)"/>
<ellipse cx="520" cy="858" rx="430" ry="95" fill="url(#sombra)"/>
</g></svg>"""


func _init() -> void:
	_dibujar.call_deferred()


func _dibujar() -> void:
	var icono := Image.new()
	icono.load_svg_from_string(FONDO)
	icono.convert(Image.FORMAT_RGBA8)
	var bicho := await _foto()
	icono.blend_rect(bicho, Rect2i(0, 0, LADO, LADO), Vector2i.ZERO)
	icono.save_png(SALIDA)
	quit()


## El castañito solo, con el fondo transparente.
func _foto() -> Image:
	var estudio := SubViewport.new()
	estudio.size = Vector2i(LADO, LADO) * 2
	estudio.transparent_bg = true
	estudio.own_world_3d = true
	estudio.msaa_3d = Viewport.MSAA_8X
	estudio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(estudio)

	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color.TRANSPARENT
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("7d86c0")
	ambiente.ambient_light_energy = 0.45
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	estudio.add_child(mundo)
	_luz(estudio, Color("ffdcae"), 1.05, Vector3(-42, 40, 0))
	_luz(estudio, Color("8fb0ff"), 1.5, Vector3(-25, 205, 0))

	# Solo el modelo, sin lo que lo hace moverse.
	var bicho: Node = load("res://escenas/escarabajo.tscn").instantiate()
	var modelo: Node3D = bicho.get_node("Modelo")
	for nodo: Node in modelo.find_children("*", "", true, false):
		nodo.owner = null
	modelo.owner = null
	bicho.remove_child(modelo)
	bicho.free()
	estudio.add_child(modelo)
	var animacion: AnimationPlayer = modelo.get_node("AnimationPlayer")
	animacion.play(&"quieto")
	animacion.seek(0.1, true)
	animacion.pause()

	var camara := Camera3D.new()
	camara.fov = 28.0
	estudio.add_child(camara)
	var centro := Vector3(-0.005, 0.262, 0.03)
	var desde := Vector3(0.0, 0.26, 1.0).rotated(Vector3.UP, deg_to_rad(27.0)).normalized() * 1.46
	camara.look_at_from_position(centro + desde, centro)
	camara.make_current()
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var foto := estudio.get_texture().get_image()
	foto.convert(Image.FORMAT_RGBA8)
	foto.resize(LADO, LADO, Image.INTERPOLATE_LANCZOS)
	return foto


func _luz(donde: Node, color: Color, energia: float, giro: Vector3) -> void:
	var luz := DirectionalLight3D.new()
	luz.light_color = color
	luz.light_energy = energia
	luz.rotation_degrees = giro
	donde.add_child(luz)
