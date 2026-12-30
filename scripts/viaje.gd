extends CanvasLayer
## Lleva al personaje de una zona a otra detrás de un fundido a negro. Está siempre cargado, con el nombre «Viaje».
## Funde también con el juego parado, que es como está en el menú de inicio.
## Cada zona visitada se guarda entera y parada, fuera del árbol, así que al volver está como se dejó.

## El grupo de los sitios de cada zona en los que se puede aparecer, y hacia dónde se mira en cada uno.
const LLEGADA := &"llegada"
## Fotogramas que se esperan a oscuras: la cámara se coloca, y el tirón de cargar la zona no se come el fundido.
const ASENTARSE := 4

@export_range(0.1, 5.0, 0.1, "suffix:s") var al_llegar := 0.8

## Por la ruta de su escena.
var _zonas: Dictionary[String, Node] = {}
var _yendose := false
var _paso: Tween

@onready var _negro: ColorRect = %Negro


func _ready() -> void:
	hide()


## Las zonas guardadas no están en el árbol, así que nadie más las borra al cerrar el juego.
func _exit_tree() -> void:
	_olvidar_zonas()


func _olvidar_zonas() -> void:
	for zona: Node in _zonas.values():
		if is_instance_valid(zona) and zona.get_parent() == null:
			zona.free()
	_zonas.clear()


## A qué zona, en cuál de sus llegadas y lo que tarda en quedarse a negro.
func ir(destino: String, llegada: StringName, al_irse: float) -> void:
	a_oscuras(al_irse, _cambiar_de_zona.bind(ResourceUID.ensure_path(destino), llegada))


## A una escena que no es una zona de la historia, y con ella se empieza de cero: de las zonas no se guarda nada.
func empezar_en(escena: String, al_irse: float) -> void:
	a_oscuras(al_irse, _cambiar_de_escena.bind(escena))


## Al menú de inicio, que está en la escena con la que se abre el juego.
func al_menu(al_irse: float) -> void:
	empezar_en(ProjectSettings.get_setting("application/run/main_scene"), al_irse)


## Funde a negro, hace algo mientras no se ve y se aclara. Lo que se tarda en quedarse a negro.
func a_oscuras(al_irse: float, que: Callable) -> void:
	if _yendose:
		return
	_yendose = true
	await _fundir(1.0, al_irse)
	que.call()
	for i in ASENTARSE:
		await get_tree().physics_frame
		await get_tree().process_frame
	# Desde aquí ya se puede salir otra vez, aunque no se haya aclarado del todo.
	_yendose = false
	await _fundir(0.0, al_llegar)


func _cambiar_de_zona(ruta: String, llegada: StringName) -> void:
	var arbol := get_tree()
	var vieja := arbol.current_scene
	var antes := _jugador()
	_zonas[vieja.scene_file_path] = vieja
	arbol.root.remove_child(vieja)
	if not _zonas.has(ruta):
		_zonas[ruta] = (load(ruta) as PackedScene).instantiate()
	arbol.root.add_child(_zonas[ruta])
	arbol.current_scene = _zonas[ruta]
	var jugador := _jugador()
	jugador.mochila = antes.mochila
	jugador.memoria = antes.memoria
	jugador.maldad = antes.maldad
	var sitio := _llegada(llegada)
	jugador.colocar(sitio.global_position, sitio.global_rotation.y)
	jugador.liberar()


func _cambiar_de_escena(escena: String) -> void:
	_olvidar_zonas()
	get_tree().paused = false
	get_tree().change_scene_to_file(escena)


func _llegada(cual: StringName) -> Node3D:
	for sitio: Node3D in get_tree().get_nodes_in_group(LLEGADA):
		if sitio.name == cual:
			return sitio
	push_error("No hay ninguna llegada «%s» en %s" % [cual, get_tree().current_scene.scene_file_path])
	return get_tree().get_first_node_in_group(LLEGADA)


func _jugador() -> Jugador:
	return get_tree().get_first_node_in_group(Jugador.GRUPO)


func _fundir(hasta: float, segundos: float) -> void:
	if _paso:
		_paso.kill()
	show()
	_paso = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_paso.tween_property(_negro, ^"color:a", hasta, segundos)
	await _paso.finished
	visible = hasta > 0.0
