class_name AjustesBicho
extends Resource
## Números de un bicho que pasea, avisa y embiste, para ajustarlos probando el juego sin tocar código.

@export_group("Paseo", "paseo_")
@export_range(0.1, 10.0, 0.05, "suffix:m/s") var paseo_velocidad := 0.85
## Cuánto se aleja paseando del centro de su zona.
@export_range(0.5, 20.0, 0.1, "suffix:m") var paseo_radio := 3.5
## Lo que se queda quieto entre un paseo y otro: mínimo y máximo, en segundos.
@export var paseo_pausa := Vector2(0.6, 2.2)
## Lo rápido que sale de su guarida.
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var salida_velocidad := 2.0
@export_group("Aviso")
@export_range(0.5, 30.0, 0.1, "suffix:m") var ve_hasta := 5.0
## Si ya está avisando, hay que alejarse esto más para que lo deje.
@export_range(0.0, 10.0, 0.1, "suffix:m") var margen_para_dejarlo := 1.0
@export_range(0.0, 5.0, 0.05, "suffix:s") var aviso := 0.8
## Lo que falta para embestir cuando da la última sacudida, la más fuerte, y se echa atrás para coger impulso.
@export_range(0.01, 5.0, 0.01, "suffix:s") var ultima_sacudida := 0.2
## Lo que retrocede con ella. Es lo que recorren las patas en la animación, en fuentes/escarabajo/escarabajo.py.
@export_range(0.0, 2.0, 0.01, "suffix:m") var retroceso := 0.17
@export_group("Embestida", "embestida_")
@export_range(0.1, 30.0, 0.1, "suffix:m/s") var embestida_velocidad := 7.0
@export_range(0.5, 30.0, 0.1, "suffix:m") var embestida_largo := 6.0
@export_range(1.0, 200.0, 1.0, "suffix:m/s²") var embestida_aceleracion := 50.0
@export_range(1.0, 200.0, 1.0, "suffix:m/s²") var embestida_freno := 22.0
## Más despacio que esto, chocar solo lo para.
@export_range(0.0, 30.0, 0.1, "suffix:m/s") var embestida_minimo_para_volcar := 3.0
@export_group("Al golpearse")
## Los castañazos que lo matan. El último golpe tiene que ser siempre uno. Una patada floja en plena embestida debilita como
## uno, pero no lo remata. Panza arriba basta con uno.
@export_range(1, 20) var castanazos := 2
## Las patadas normales que lo debilitan tanto como un castañazo.
@export_range(1, 20) var patadas_por_castanazo := 2
@export_range(0.0, 10.0, 0.1, "suffix:s") var volcado := 3.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var lanzado := 1.0
## Lo que tarda en volver a la carga después de embestir, de una patada o de estar panza arriba.
@export_range(0.0, 10.0, 0.1, "suffix:s") var descanso := 1.0
## Cuanto más pesa, menos lejos lo manda la misma patada.
@export_range(0.05, 20.0, 0.05, "suffix:kg") var peso := 0.7
## Una patada en plena embestida lo manda estas veces más lejos.
@export_range(1.0, 5.0, 0.1) var de_frente := 1.5
## Al estamparse, lo que sale hacia atrás y hacia arriba.
@export var rebote := Vector2(1.6, 2.2)
@export_range(0.1, 100.0, 0.5, "suffix:m/s²") var roce := 7.0
## Lo más rápido que sale por una patada, para que un castañazo no lo mande muy lejos de su zona.
@export_range(0.1, 50.0, 0.1, "suffix:m/s") var lanzado_tope := 6.5
## Al dar al personaje, lo que lo manda hacia atrás y hacia arriba.
@export var empujon := Vector2(7.5, 1.8)
@export_group("Movimiento")
## Lo rápido que se gira hacia donde va.
@export_range(0.1, 30.0, 0.1) var giro := 7.0
## Velocidad para la que está hecha la animación de andar: las patas no resbalan.
@export_range(0.05, 10.0, 0.05, "suffix:m/s") var velocidad_de_la_animacion := 0.85
@export_range(0.0, 1.0, 0.01, "suffix:s") var mezcla_de_animaciones := 0.12
## Más corta, porque el retroceso dura muy poco.
@export_range(0.0, 1.0, 0.01, "suffix:s") var mezcla_del_retroceso := 0.04
