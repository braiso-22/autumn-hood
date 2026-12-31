extends SceneTree
## Juega una partida entre NPC para grabarla, sin marcador, nombres ni menú. La lanza grabar.sh.
## Con la misma semilla sale siempre la misma, mientras no cambie el juego. Dice «INI» y el fotograma en el que empieza el tiempo.
## También dice cuándo pasa algo, en segundos, para elegir el trozo: puntos y, en el hielo, quién se congela y quién cae al agua.


func _initialize() -> void:
	var como := {}
	for dato in OS.get_cmdline_user_args():
		como[dato.get_slice("=", 0)] = str_to_var(dato.get_slice("=", 1))
	seed(como.semilla)
	var escena = load("res://escenas/minijuegos/minijuegos.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	var partida = escena._preparacion.partida
	for persona in partida.personas.duplicate():
		partida.salir(persona)
	escena._preparacion._al_cambiar_de_juego(como.juego)
	partida.minutos = 5
	partida.nivel = 2
	partida.poner_npcs(como.npc)
	escena._jugar()
	var encuentro = escena._partido
	encuentro.get_node("Pausa").free()
	encuentro.get_node("Interfaz").hide()
	escena._camara.hueco_arriba = 0.0
	escena._camara.margen = 0.9
	escena._camara.minimo = 9.0
	while not encuentro._jugando:
		await process_frame
	var inicio := Engine.get_process_frames()
	print("INI ", inicio)
	var juego = escena._juego
	var cuando := func(que: String) -> void: print("PASA %.1f %s" % [(Engine.get_process_frames() - inicio) / 30.0, que])
	juego.punto.connect(func(_quien, _a_quien, _donde) -> void: cuando.call("punto"))
	var antes := {}
	for i in int(como.segundos * 30.0):
		await process_frame
		for quien in juego.concursantes:
			var esta := "agua" if como.juego == 3 and quien.fuera() else "helado" if quien.jugador.congelado() else ""
			if esta != antes.get(quien, ""):
				cuando.call("%s: %s, antes %s" % [quien.datos.nombre, esta, antes.get(quien, "")])
				antes[quien] = esta
	quit()
