class_name Terreno
extends Area3D
## Trozo de suelo que suena distinto al pisarlo. Su forma de choque marca hasta dónde llega.
## Quien pisa no sabe de suelos: pide aquí los pasos del sitio donde está.

const CAPA := 1 << 4

@export var pasos: AudioStream


## Deja puestos los pasos del terreno en el que está ese sonido; fuera de todos, los de siempre.
static func poner_pasos(sonido: AudioStreamPlayer3D, de_siempre: AudioStream) -> void:
	var terreno := _donde(sonido)
	var suena := terreno.pasos if terreno else de_siempre
	# Ponerlos otra vez cortaría lo que aún esté sonando.
	if sonido.stream != suena:
		sonido.stream = suena


static func _donde(nodo: Node3D) -> Terreno:
	var consulta := PhysicsPointQueryParameters3D.new()
	consulta.position = nodo.global_position
	consulta.collision_mask = CAPA
	consulta.collide_with_areas = true
	consulta.collide_with_bodies = false
	var encontrados := nodo.get_world_3d().direct_space_state.intersect_point(consulta, 1)
	return encontrados[0].collider if encontrados else null
