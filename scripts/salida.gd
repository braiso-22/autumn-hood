class_name Salida
extends Node
## Lleva al personaje a otra zona. Cuándo, se decide conectando «salir» en la escena.

@export_file("*.tscn") var destino: String
## El nombre del sitio del destino en el que se aparece, uno de los de su grupo «llegada».
@export var llegada := &"Llegada"
## Lo que tarda la pantalla en quedarse a negro.
@export_range(0.1, 5.0, 0.1, "suffix:s") var al_irse := 0.6


func salir() -> void:
	Viaje.ir(destino, llegada, al_irse)


## Para un sitio por el que se sale andando.
func al_entrar(cuerpo: Node3D) -> void:
	if cuerpo is Jugador:
		salir()
