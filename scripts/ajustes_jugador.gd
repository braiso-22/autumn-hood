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
## Lo rápido que se gira hacia donde camina.
@export_range(0.1, 30.0, 0.1) var giro := 20.0
## Velocidad para la que está hecha la zancada: los pies no resbalan. Si se cambia, hay que cambiar también
## VEL en fuentes/encapuchado/esqueleto.py y regenerar el modelo.
@export_range(0.1, 10.0, 0.01, "suffix:m/s") var velocidad_de_la_animacion := 2.4
@export_range(0.0, 1.0, 0.01, "suffix:s") var mezcla_de_animaciones := 0.18
@export_group("Dash", "dash_")
@export_range(0.1, 10.0, 0.1, "suffix:m") var dash_distancia := 3.6
@export_range(0.05, 1.0, 0.01, "suffix:s") var dash_duracion := 0.4
## Tiempo hasta poder repetirlo, contado desde que termina. Con 0 se pueden encadenar.
@export_range(0.0, 10.0, 0.1, "suffix:s") var dash_recarga := 0.0
## Lo rápido que mueve los pies, como en un sprint.
@export_range(1.0, 30.0, 0.5) var dash_pasos_por_segundo := 12.0
@export_group("")
## Lo que tarda en tomar la postura del dash.
@export_range(0.0, 0.5, 0.01, "suffix:s") var mezcla_del_dash := 0.05
