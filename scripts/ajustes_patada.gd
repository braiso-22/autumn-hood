class_name AjustesPatada
extends Resource
## Números de la patada, para ajustarlos probando el juego sin tocar código.
## Lo que alcanza no está aquí: es la forma de choque de la patada en la escena del personaje.

@export_range(0.1, 2.0, 0.01, "suffix:s") var duracion := 0.4
## En qué parte de la patada llega el pie: 0 al empezar y 1 al acabar. Es la de la animación, en fuentes/encapuchado/esqueleto.py.
@export_range(0.0, 1.0, 0.01) var momento_del_golpe := 0.33
@export_group("Carga")
## Lo que tarda la pierna en llegar atrás del todo, quieto y manteniendo la tecla de correr.
@export_range(0.05, 2.0, 0.01, "suffix:s") var tiempo_de_carga := 0.4
## En qué parte de la patada tiene la pierna atrás: la fuerte, quieto, empieza desde ahí. Es la de la animación, como el momento del golpe.
@export_range(0.0, 1.0, 0.01) var pierna_atras := 0.17
@export_group("Golpe")
## Empujón hacia delante con el personaje parado.
@export_range(0.0, 50.0, 0.1, "suffix:N·s") var impulso_parado := 1.2
## Empujón hacia delante a la velocidad del sprint.
@export_range(0.0, 50.0, 0.1, "suffix:N·s") var impulso_esprintando := 7.0
## Con 1, el empujón crece a la par que la velocidad; con más, las patadas sin esprintar llegan menos lejos.
@export_range(1.0, 4.0, 0.1) var curva := 2.0
## Empujón hacia arriba con el personaje parado.
@export_range(0.0, 20.0, 0.05, "suffix:N·s") var arriba_parado := 0.9
## Empujón hacia arriba a la velocidad del sprint.
@export_range(0.0, 20.0, 0.05, "suffix:N·s") var arriba_esprintando := 2.24
@export_group("Castañazo")
## Lo que se congela el juego con la patada más fuerte.
@export_range(0.0, 0.5, 0.01, "suffix:s") var congelacion := 0.1
## Las patadas más flojas no son un castañazo: 0 es parado, 0.28 andando, 0.42 a la carrera y 1 esprintando.
@export_range(0.0, 1.0, 0.01) var fuerza_minima := 0.6
## Lo que gasta cada uno al darlo, aunque no dé a nada: 1 es el círculo entero.
@export_range(0.0, 1.0, 0.005) var aguante_por_castanazo := 0.125
## Por cuánto se multiplica ese gasto si le da a un enemigo o a algo duro.
@export_range(1.0, 5.0, 0.1) var aguante_contra_lo_que_cansa := 2.0
## Cada castañazo suena más agudo al azar, como mucho estos semitonos. Nunca más grave que el sonido original.
@export_range(0.0, 12.0, 0.5, "suffix:semitonos") var variacion_de_tono := 5.0


func es_castanazo(fuerza: float) -> bool:
	return fuerza >= fuerza_minima
