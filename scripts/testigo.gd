class_name Testigo
extends AudioStreamPlayer3D
## Algo grande, en lo oscuro, que se entera de cada bicho muerto: lo apunta en la maldad del personaje y gruñe.
## De qué muertes se entera se decide conectando a «apuntar» las guaridas de la escena.

@export var jugador: Jugador
## El de la primera muerte, el de la segunda... De más lejos a más cerca. A partir del último, siempre ese.
@export var grunidos: Array[AudioStream]
## Lo que tarda en gruñir, para que no lo tape el castañazo.
@export_range(0.1, 10.0, 0.1, "suffix:s") var espera := 1.2

# Un temporizador propio, y no uno del árbol, para que se pare con la zona cuando se sale de ella.
@onready var _reloj := Timer.new()


func _ready() -> void:
	_reloj.one_shot = true
	_reloj.timeout.connect(_grunir)
	add_child(_reloj)


func apuntar() -> void:
	jugador.maldad.sumar_muerte()
	_reloj.start(espera)


func _grunir() -> void:
	stream = grunidos[mini(jugador.maldad.muertes(), grunidos.size()) - 1]
	play()
