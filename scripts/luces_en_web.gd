extends Node
## Prepara para la web (renderizador Compatibility) cada luz con sombra que llega al árbol. En Windows y Mac no hace nada.
## Allí se suma en sRGB y brilla de más, así que se baja; y la sombra de la luna se dibuja en una sola pasada, que es lo que más cuesta en un navegador.
## Está siempre cargado, con el nombre «LucesEnWeb».

## Parte de su energía con la que una luz con sombra se ve como en Forward+. Elegida comparando las dos imágenes.
const PARTE := 0.35
## Las zonas salen del árbol y vuelven: así cada luz se baja una sola vez.
const HECHA := &"bajada_en_web"


func _enter_tree() -> void:
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		get_tree().node_added.connect(_al_llegar)


func _al_llegar(nodo: Node) -> void:
	var luz := nodo as Light3D
	if luz == null or not luz.shadow_enabled or luz.has_meta(HECHA):
		return
	luz.set_meta(HECHA, true)
	luz.light_energy *= PARTE
	if luz is DirectionalLight3D:
		(luz as DirectionalLight3D).directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
