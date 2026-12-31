extends SceneTree
## Enseña los fotogramas de una carpeta, uno detrás de otro, para que Godot los grabe en Theora, que es el único vídeo que reproduce. La lanza grabar.sh.


func _initialize() -> void:
	var carpeta := OS.get_cmdline_user_args()[0]
	var cuadro := TextureRect.new()
	cuadro.set_anchors_preset(Control.PRESET_FULL_RECT)
	cuadro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	root.add_child(cuadro)
	for archivo in DirAccess.get_files_at(carpeta):
		cuadro.texture = ImageTexture.create_from_image(Image.load_from_file(carpeta.path_join(archivo)))
		await process_frame
	quit()
