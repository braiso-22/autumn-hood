class_name AjustesMinijuegos
extends Resource
## Lo que se puede elegir al preparar una partida, y los tiempos de una ronda.

## En orden: los dos primeros son los de los equipos. Tiene que haber tantos como gente cabe.
@export var distintivos: Array[Distintivo] = []
@export var niveles: Array[AjustesNpc] = []
## Se reparten al azar.
@export var nombres: Array[String] = []
@export var minutos: Array[int] = [1, 2, 3, 5]
@export_group("Ronda")
@export_range(0.1, 3.0, 0.05, "suffix:s") var cada_numero := 0.7
## Lo que se celebra un gol antes de volver a sacar.
@export_range(0.0, 10.0, 0.1, "suffix:s") var celebracion := 2.4
## Al quedar esto, la música se acelera.
@export_range(0.0, 120.0, 1.0, "suffix:s") var ultimos_segundos := 30.0
