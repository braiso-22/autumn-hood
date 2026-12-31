class_name AjustesGigante
extends Resource
## Números de la pelea con el castañito gigante, para ajustarlos probando el juego sin tocar código. Hay uno por camino.

@export_group("Rondas")
@export_range(1, 10) var rondas := 3
@export_range(1, 10) var bellotazos_por_ronda := 3
## Si no, huye con el último bellotazo.
@export var hay_que_matarlo := false
## Las veces que puede tirar al personaje antes de que se desmaye y haya que empezar de nuevo. Cero si da igual.
@export_range(0, 50) var caidas_que_aguanta_el_jugador := 5
## La cara con la que pelea.
@export var gesto := Cara.Gesto.ENFADADO
## En la última ronda se le ponen los ojos rojos.
@export var ojos_rojos_al_final := true
## Lo rápido que va en la última ronda, comparado con las demás. No cambian ni la risa ni lo que tardan en caer las bellotas.
@export_range(0.5, 3.0, 0.05) var prisa_al_final := 1.0
## La música de la pelea: un trozo por ronda, en orden.
@export var musica: AudioStreamInteractive
@export_group("Ataque")
## Lo que se ríe cuando lo tira. Mientras tanto no ataca.
@export_range(0.0, 5.0, 0.1, "suffix:s") var risa := 1.2
## Lo que pasa entre un ataque y el siguiente.
@export_range(0.5, 20.0, 0.1, "suffix:s") var ritmo := 4.0
## Lo que tarda en atacar por primera vez al caer en un sitio.
@export_range(0.5, 20.0, 0.1, "suffix:s") var al_aterrizar := 1.8
## La parte final de la espera en la que se le ve venir.
@export_range(0.1, 5.0, 0.05, "suffix:s") var aviso := 0.8
## A quien esté más cerca que esto cuando golpea el suelo, o cuando cae, lo tira.
@export_range(0.0, 10.0, 0.1, "suffix:m") var alcance_del_golpe := 2.8
## Al dar al personaje, lo que lo manda hacia atrás y hacia arriba.
@export var empujon := Vector2(8.5, 2.2)
@export_group("Bellotas")
@export_range(1, 20) var bellotas := 4
## A qué distancia de él caen: mínimo y máximo, en metros.
@export var caen_a := Vector2(2.6, 5.5)
@export_group("Embestida", "embestida_")
## Embiste y golpea el suelo, por turnos.
@export var embiste := false
## Las gotas de resina que se le caen al personaje si le da.
@export_range(0, 20) var embestida_resina := 3
@export_range(0.1, 30.0, 0.1, "suffix:m/s") var embestida_velocidad := 7.5
@export_range(0.5, 30.0, 0.1, "suffix:m") var embestida_largo := 7.0
@export_range(1.0, 200.0, 1.0, "suffix:m/s²") var embestida_aceleracion := 30.0
@export_range(1.0, 200.0, 1.0, "suffix:m/s²") var embestida_freno := 22.0
@export_group("Movimiento")
@export_range(0.1, 5.0, 0.05, "suffix:s") var salto_duracion := 1.1
@export_range(0.5, 20.0, 0.1, "suffix:m") var salto_altura := 5.0
## Lo que retumba el suelo al saltar y al caer con los ojos rojos.
@export_range(0.0, 5.0, 0.1, "suffix:s") var salto_retumba := 0.9
## Lo que retumba cuando la bomba lo mata.
@export_range(0.0, 10.0, 0.1, "suffix:s") var explosion_retumba := 2.4
## Lo rápido que se gira hacia el personaje.
@export_range(0.1, 30.0, 0.1) var giro := 5.0
