extends Node3D
# Montaje con el que se hicieron las capturas: materiales, luces de estudio y camara. No forma parte del juego.
# Uso: godot --path . res://escena_con_este_script.tscn -- ruta/de/la/captura.png
var ruido := NoiseTexture2D.new()

func vestir(p: Node3D) -> void:
	var trama: Texture2D = load("res://assets/encapuchado/trama.png")
	for n: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
		var m := ShaderMaterial.new()
		match String(n.name):
			"cabeza":
				m.shader = load("res://shaders/encapuchado.gdshader"); m.set_shader_parameter("capucha", 1.0)
				m.set_shader_parameter("dibujo", (n.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
			"piel": m.shader = load("res://shaders/personaje.gdshader"); m.set_shader_parameter("rugosidad", 0.88); m.set_shader_parameter("pelusa", 0.15); m.set_shader_parameter("grano", 0.03)
			"hilo": m.shader = load("res://shaders/personaje.gdshader"); m.set_shader_parameter("rugosidad", 1.0); m.set_shader_parameter("pelusa", 0.1); m.set_shader_parameter("grano", 0.16)
			_:
				m.shader = load("res://shaders/arpillera.gdshader"); m.set_shader_parameter("trama", trama)
				if n.name == &"venda": m.set_shader_parameter("hebra", 0.0030); m.set_shader_parameter("relieve", 0.6)
				if n.name == &"pantalon": m.set_shader_parameter("hebra", 0.0026); m.set_shader_parameter("relieve", 0.5)
		m.set_shader_parameter("ruido", ruido); n.material_override = m

func _ready() -> void:
	var fn := FastNoiseLite.new(); fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; fn.frequency = 0.012; fn.fractal_octaves = 4
	ruido.width = 512; ruido.height = 512; ruido.seamless = true; ruido.generate_mipmaps = true; ruido.noise = fn; await ruido.changed
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("cfc4b4"); e.ambient_light_energy = 0.30; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.tonemap_white = 4.0
	e.ssao_enabled = true; e.ssao_radius = 0.12; e.ssao_intensity = 2.5; e.ssao_light_affect = 0.3; e.glow_enabled = true; e.glow_intensity = 0.5; e.glow_bloom = 0.0; e.glow_hdr_threshold = 1.3; add_child(we)
	for l: Array in [[Vector3(-38, -28, 0), Color("fff0dc"), 1.35, true], [Vector3(-15, 60, 0), Color("cfdcf0"), 0.35, false], [Vector3(-30, 165, 0), Color("ffe2bd"), 0.4, true]]:
		var d := DirectionalLight3D.new(); d.rotation_degrees = l[0]; d.light_color = l[1]; d.light_energy = l[2]; d.shadow_enabled = l[3]; d.shadow_bias = 0.02; d.shadow_normal_bias = 1.0
		d.directional_shadow_max_distance = 6.0; d.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; d.light_angular_distance = 1.5; add_child(d)
	var p: Node3D = load("res://assets/encapuchado/encapuchado.glb").instantiate(); add_child(p); p.rotation_degrees.y = -20; vestir(p)
	var cam := Camera3D.new(); add_child(cam); cam.fov = 13; cam.look_at_from_position(Vector3(0, 0.70, 5.2), Vector3(0, 0.53, 0))
	for i in 8: await RenderingServer.frame_post_draw
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()
