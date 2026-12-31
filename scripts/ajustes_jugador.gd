class_name AjustesJugador
extends Resource
## Números del movimiento del jugador, para ajustarlos probando el juego sin tocar código.

@export_range(0.1, 10.0, 0.05, "suffix:m/s") var velocidad := 2.55
## Por cuánto se multiplica la velocidad al correr: 1.5 es un 50 % más.
@export_range(1.0, 3.0, 0.05) var aumento_al_correr := 1.5
## Tiempo caminando sin parar hasta que empieza a coger velocidad.
@export_range(0.0, 5.0, 0.05, "suffix:s") var tiempo_hasta_correr := 0.6
## Lo que tarda en pasar de caminar a correr.
@export_range(0.0, 3.0, 0.05, "suffix:s") var transicion_a_correr := 0.4
@export_range(0.1, 100.0, 0.5, "suffix:m/s²") var aceleracion := 18.0
## Lo fuerte que frena y cambia de dirección: más alto, menos derrape.
@export_range(0.1, 100.0, 0.5, "suffix:m/s²") var agarre := 45.0
## Sobre hielo: la velocidad se acerca poco a poco a la que se pide, también al cambiar de rumbo y esprintando.
@export var patina := false
## Lo rápido que se gira hacia donde camina.
@export_range(0.1, 30.0, 0.1) var giro := 20.0
## En marcha, cuánto se puede apartar de su rumbo algo golpeable para que aún lo mire.
@export_range(0.0, 180.0, 1.0, "radians_as_degrees") var giro_en_marcha := deg_to_rad(60.0)
## Velocidad para la que está hecha la zancada: los pies no resbalan. Si se cambia, hay que cambiar también
## VEL en fuentes/encapuchado/esqueleto.py y regenerar el modelo.
@export_range(0.1, 10.0, 0.01, "suffix:m/s") var velocidad_de_la_animacion := 2.4
@export_range(0.0, 1.0, 0.01, "suffix:s") var mezcla_de_animaciones := 0.18
## Lo que tarda en empezar a verse la patada. Corto, para que la tecla responda al momento.
@export_range(0.0, 0.5, 0.01, "suffix:s") var mezcla_de_la_patada := 0.04
@export_group("Sprint", "sprint_")
@export_range(0.1, 20.0, 0.1, "suffix:m/s") var sprint_velocidad := 9.0
@export_range(0.1, 200.0, 0.5, "suffix:m/s²") var sprint_aceleracion := 45.0
## Lo que dura el círculo de aguante, de lleno a vacío.
@export_range(0.5, 60.0, 0.5, "suffix:s") var sprint_duracion := 4.0
## Cuántas veces más lento se recupera que se gasta: con 1, igual de rápido. Vale siempre, también cansado.
@export_range(0.1, 10.0, 0.1) var sprint_lentitud_al_recuperar := 1.0
## Al gastarlo todo, tiempo que pasa andando despacio y sin poder correr.
@export_range(0.0, 10.0, 0.1, "suffix:s") var sprint_cansancio := 4.0
## Lo rápido que mueve los pies.
@export_range(1.0, 30.0, 0.5) var sprint_pasos_por_segundo := 12.0
## Lo que tarda en tomar la postura del sprint.
@export_range(0.0, 0.5, 0.01, "suffix:s") var sprint_mezcla := 0.05
@export_group("Resbalón", "resbalon_")
## Hasta cuánto se puede desviar de ir derecho contra algo y que aún lo pare del todo.
@export_range(0.0, 90.0, 0.5, "radians_as_degrees") var resbalon_de_frente := deg_to_rad(7.0)
## Desde qué desvío sigue por el costado sin perder nada de rapidez.
@export_range(0.0, 90.0, 0.5, "radians_as_degrees") var resbalon_del_todo := deg_to_rad(37.0)
## De frente contra un borde del escenario, hasta dónde busca a cada lado por dónde seguir.
@export_range(0.0, 10.0, 0.1, "suffix:m") var resbalon_busca_salida := 2.4
@export_group("Derribo", "derribo_")
## Lo que tarda en levantarse desde que le dan.
@export_range(0.1, 5.0, 0.05, "suffix:s") var derribo_en_el_suelo := 0.8
## Lo que lo frena mientras se desliza: más alto, menos lejos llega.
@export_range(0.1, 100.0, 0.5, "suffix:m/s²") var derribo_roce := 14.0
@export_group("Congelado", "congelado_")
## Lo que lo frena mientras se desliza dentro del hielo.
@export_range(0.1, 100.0, 0.1, "suffix:m/s²") var congelado_roce := 1.8
