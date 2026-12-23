extends Node3D
var ruido := NoiseTexture2D.new()
func _ready() -> void:
	seed(3)
	var fn := FastNoiseLite.new(); fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; fn.frequency = 0.012; fn.fractal_octaves = 4
	ruido.width = 512; ruido.height = 512; ruido.seamless = true; ruido.generate_mipmaps = true; ruido.noise = fn
	await ruido.changed
	var casa: Node3D = load("res://assets/casita/casita.glb").instantiate(); add_child(casa)
	# nombre: rugosidad, fuerza de pincel, escala, emision
	var cfg := {
		"plaster": [0.95, 0.055, Vector3(0.25, 0.25, 0.25)], "wood": [0.75, 0.22, Vector3(1.2, 0.12, 1.2)],
		"brick": [0.95, 0.30, Vector3(0.9, 0.9, 0.9)], "tile": [0.65, 0.20, Vector3(0.7, 0.7, 0.7)], "stone": [0.92, 0.17, Vector3(0.6, 0.6, 0.6)],
		"metal": [0.4, 0.06, Vector3.ONE], "leafblob": [0.9, 0.1, Vector3.ONE], "petal": [0.7, 0.05, Vector3.ONE],
		"glass": [1.0, 0.0, Vector3(0.5, 0.5, 0.5)], "glow": [0.5, 0.0, Vector3.ONE]}
	for n: MeshInstance3D in casa.find_children("*", "MeshInstance3D", true, false):
		var m := ShaderMaterial.new()
		if n.name == &"leaf":
			m.shader = load("res://shaders/hojas.gdshader")
		else:
			var c: Array = cfg[String(n.name)]
			m.shader = load("res://shaders/pintado.gdshader"); m.set_shader_parameter("ruido", ruido)
			m.set_shader_parameter("rugosidad", c[0]); m.set_shader_parameter("pincel", c[1]); m.set_shader_parameter("escala", c[2])
			var viejo: Array = {"wood": [0.9, 0.0, 0.25], "stone": [0.0, 0.85, 0.5], "brick": [0.0, 0.45, 0.5], "plaster": [0.0, 0.35, 0.6], "tile": [0.0, 0.5, 0.0]}.get(String(n.name), [0.0, 0.0, 0.0])
			if n.name == &"glass": m.set_shader_parameter("rim", 0.0)
			m.set_shader_parameter("desgaste", viejo[0]); m.set_shader_parameter("musgo", viejo[1]); m.set_shader_parameter("suciedad", viejo[2])
		n.material_override = m; n.set_meta("m", m)
	_suelo()
	var sol := DirectionalLight3D.new(); sol.rotation_degrees = Vector3(-42, 38, 0); sol.light_color = Color("fff0d2"); sol.light_energy = 1.12; sol.shadow_bias = 0.06; sol.shadow_normal_bias = 3.5
	sol.shadow_enabled = true; sol.light_angular_distance = 1.2; sol.directional_shadow_max_distance = 40.0; sol.shadow_blur = 1.4; add_child(sol)
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e
	var sky := ProceduralSkyMaterial.new(); sky.sky_top_color = Color("6db7e8"); sky.sky_horizon_color = Color("d9f0f7"); sky.ground_horizon_color = Color("d9f0f7"); sky.ground_bottom_color = Color("d9f0f7")
	e.sky = Sky.new(); e.sky.sky_material = sky; e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("c3d3f2"); e.ambient_light_energy = 0.50
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.tonemap_white = 4.0
	e.ssao_enabled = true; e.ssao_radius = 0.7; e.ssao_intensity = 2.2; e.ssao_light_affect = 0.15
	e.glow_enabled = true; e.glow_intensity = 0.35; e.glow_bloom = 0.04
	e.fog_enabled = true; e.fog_light_color = Color("d4ecf4"); e.fog_density = 0.004; e.fog_sky_affect = 0.0
	e.adjustment_enabled = true; e.adjustment_saturation = 1.14; e.adjustment_contrast = 1.07
	add_child(we)
	var cam := Camera3D.new(); add_child(cam)
	var luces: Array[OmniLight3D] = []
	for p: Vector3 in [Vector3(-1.65, 1.6, 2.15), Vector3(0.98, 1.5, 2.4)]:
		var o := OmniLight3D.new(); o.position = p; o.light_color = Color("ffb45e"); o.omni_range = 5.0; o.light_energy = 0.0; o.shadow_enabled = p.x < 0.0; o.shadow_blur = 2.5; o.light_size = 0.08; add_child(o); luces.append(o)
	var args := OS.get_cmdline_user_args()
	if args.is_empty(): cam.look_at_from_position(Vector3(5.2, 4.2, 10.4), Vector3(-0.6, 1.7, 0)); cam.fov = 38; return
	var tomas := {"frente": [Vector3(5.2, 4.2, 10.4), Vector3(-0.7, 1.75, 0), 38.0], "detalle": [Vector3(2.3, 2.3, 5.6), Vector3(0.15, 1.35, 1.6), 42.0],
		"juego": [Vector3(0.0, 8.5, 13.5), Vector3(-0.6, 1.3, 0.6), 34.0], "noche": [Vector3(3.4, 2.7, 9.6), Vector3(-0.7, 1.75, 0), 40.0]}
	for k: String in tomas:
		if args.size() > 1 and not k in args[1].split(","): continue
		if k == "noche":
			sol.light_color = Color("8fa8ff"); sol.light_energy = 0.35; e.ambient_light_color = Color("5a6bb0"); e.ambient_light_energy = 0.38
			sky.sky_top_color = Color("1c2a5e"); sky.sky_horizon_color = Color("5b5f9e"); sky.ground_horizon_color = Color("5b5f9e"); sky.ground_bottom_color = Color("5b5f9e"); e.fog_light_color = Color("4a5390"); e.glow_intensity = 0.8
			for o in luces: o.light_energy = 1.5
			for n: MeshInstance3D in casa.find_children("*", "MeshInstance3D", true, false):
				if n.name in [&"glass", &"glow"]: n.get_meta("m").set_shader_parameter("emision", 1.6 if n.name == &"glass" else 3.0)
		cam.fov = tomas[k][2]; cam.look_at_from_position(tomas[k][0], tomas[k][1])
		for i in 12: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(args[0] + "/" + k + ".png")
	if args.size() > 1: get_tree().quit(); return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	cam.fov = 34.0; cam.look_at_from_position(tomas["juego"][0], tomas["juego"][1])
	for i in 60: await get_tree().process_frame
	var t := Time.get_ticks_usec()
	for i in 240: await get_tree().process_frame
	print("ms por fotograma: ", snappedf((Time.get_ticks_usec() - t) / 240000.0, 0.01))
	get_tree().quit()

func _libre(p: Vector2) -> bool:
	if absf(p.x) < 2.12 and absf(p.y) < 1.80: return false
	if absf(p.x + 0.72) < 1.05 and p.y > 0 and p.y < 2.82: return false
	for q: Vector2 in [Vector2(-0.70, 2.95), Vector2(-0.52, 3.5), Vector2(-0.72, 4.05), Vector2(-0.45, 4.62), Vector2(-0.62, 5.2)]:
		if ((p - q) / Vector2(0.48, 0.32)).length() < 1.0: return false
	return true

func _suelo() -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/hierba.gdshader"); m.set_shader_parameter("ruido", ruido)
	var s := m.duplicate() as ShaderMaterial; s.set_shader_parameter("brizna", false)
	var pl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(160, 160); pl.mesh = pm; pl.material_override = s; add_child(pl)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var filas := [[0.0, 1.0], [0.4, 0.85], [0.75, 0.5]]
	var pts: Array[Vector3] = []; var uvs: Array[Vector2] = []
	for f: Array in filas:
		for lado: float in [-1.0, 1.0]:
			pts.append(Vector3(lado * 0.022 * f[1], f[0], f[0] * f[0] * 0.05)); uvs.append(Vector2(0, f[0]))
	pts.append(Vector3(0, 1, 0.05)); uvs.append(Vector2(0, 1))
	for i: int in [0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4, 4, 5, 6]:
		st.set_normal(Vector3.UP); st.set_uv(uvs[i]); st.add_vertex(pts[i])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = st.commit()
	var ts: Array[Transform3D] = []
	while ts.size() < 130000:
		var r := 17.0 * pow(randf(), 0.62); var a := randf() * TAU; var p := Vector2(cos(a), sin(a)) * r + Vector2(0, 1.5)
		if not _libre(p): continue
		var alto := randf_range(0.07, 0.14) * (1.0 + r * 0.02); var an := 1.0 + r * 0.09
		ts.append(Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(an, alto, an)), Vector3(p.x, 0, p.y)))
	mm.instance_count = ts.size()
	for i in ts.size(): mm.set_instance_transform(i, ts[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
