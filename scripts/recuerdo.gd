class_name Recuerdo
extends Node
## Une una zona con lo que el personaje sabe: en una se apunta y en otra, o en la misma, pasa algo por saberlo.

## Una sola vez, en cuanto el personaje está aquí y lo sabe, aunque se haya enterado en otra zona.
signal recordado

@export var hecho: Memoria.Hecho
@export var jugador: Jugador


func apuntar() -> void:
	jugador.memoria.apuntar(hecho)


# La memoria llega con el personaje, después de que la zona entre en el árbol; por eso se mira en cada fotograma hasta que lo sepa.
func _process(_delta: float) -> void:
	if jugador.memoria.sabe(hecho):
		set_process(false)
		recordado.emit()
