class_name AjustesCamara
extends Resource
## Números del zoom de la cámara, para ajustarlos probando el juego sin tocar código.
## La vista de juego no está aquí: es la que tenga la cámara en la escena.

@export_group("De cerca", "cerca_")
## Altura del personaje a la que mira la cámara con el zoom al máximo.
@export_range(0.0, 3.0, 0.01, "suffix:m") var cerca_altura := 1.15
@export_range(0.3, 10.0, 0.05, "suffix:m") var cerca_distancia := 1.9
## Cuánto mira hacia abajo con el zoom al máximo: 0 es a la altura de la cara.
@export_range(-10.0, 60.0, 0.5, "radians_as_degrees") var cerca_inclinacion := deg_to_rad(4.0)
@export_group("En marcha")
## Parte del recorrido hasta la que se puede acercar sin dejar de caminar. Con más de 0,45 se empiezan a cortar los pies.
@export_range(0.0, 1.0, 0.01) var tope_en_marcha := 0.45
@export_group("Gestos", "por_")
# Godot 4.8 entrega dos veces cada gesto del trackpad (la rueda no), así que en la práctica avanzan el doble.
## Parte del recorrido que avanza cada muesca de la rueda.
@export_range(0.01, 1.0, 0.01) var por_muesca := 0.12
## Parte del recorrido que avanza al separar los dedos hasta el doble.
@export_range(0.1, 5.0, 0.05) var por_pellizco := 0.6
## Parte del recorrido que avanza cada paso de deslizar dos dedos.
@export_range(0.005, 1.0, 0.005) var por_deslizar := 0.04
## Parte del recorrido que avanza en un segundo manteniendo su tecla o su botón. Con un gatillo, según lo apretado que esté.
@export_range(0.1, 5.0, 0.05) var por_segundo := 0.9
@export_group("Temblor", "temblor_")
## Lo que se mueve la imagen con el golpe más fuerte.
@export_range(0.0, 1.0, 0.01, "suffix:m") var temblor_tamano := 0.16
## La de un golpe normal. Los que retumban dicen la suya.
@export_range(0.05, 2.0, 0.01, "suffix:s") var temblor_duracion := 0.28
@export_group("Suavidad", "rapidez_")
## Lo rápido que la cámara alcanza el zoom pedido.
@export_range(0.5, 30.0, 0.5) var rapidez_al_acercar := 9.0
## Lo rápido que se aleja hasta el tope al echar a andar desde más cerca.
@export_range(0.5, 30.0, 0.5) var rapidez_al_volver := 5.0
