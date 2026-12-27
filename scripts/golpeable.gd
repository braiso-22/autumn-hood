class_name Golpeable
extends Area3D
## Algo que se puede golpear. Su forma de choque marca dónde.
## Lo que pasa al golpearlo se decide conectando «golpeado» en la escena.

## Un golpe fuerte es un castañazo.
signal golpeado(impulso: Vector3, fuerte: bool)
## Además de «golpeado», cuando el golpe es fuerte.
signal castanazo(impulso: Vector3)

## Solo recibe la patada si no hay otra cosa al alcance.
@export var de_fondo := false
## Darle un castañazo duele.
@export var duro := false
## Es alguien contra quien se pelea.
@export var enemigo := false


func golpear(impulso: Vector3, fuerte: bool) -> void:
	golpeado.emit(impulso, fuerte)
	if fuerte:
		castanazo.emit(impulso)


## Un castañazo contra esto gasta más aguante.
func cansa_mas() -> bool:
	return duro or enemigo


## La de lo que se golpea. Cero si no se mueve.
func velocidad() -> Vector3:
	var cuerpo := get_parent()
	if cuerpo is RigidBody3D:
		return (cuerpo as RigidBody3D).linear_velocity
	return (cuerpo as CharacterBody3D).velocity if cuerpo is CharacterBody3D else Vector3.ZERO


## De lo que hay en una zona, lo que tiene más cerca, salvo lo que se diga. Lo que es de fondo, solo si no hay nada más. Null si no hay nada.
static func mas_cercano(zona: Area3D, salvo: Array[Golpeable] = []) -> Golpeable:
	var elegido: Golpeable = null
	for area in zona.get_overlapping_areas():
		var candidato := area as Golpeable
		if candidato and not candidato in salvo and (elegido == null or candidato._va_antes(elegido, zona.global_position)):
			elegido = candidato
	return elegido


func _va_antes(otro: Golpeable, desde: Vector3) -> bool:
	if de_fondo != otro.de_fondo:
		return otro.de_fondo
	return desde.distance_squared_to(global_position) < desde.distance_squared_to(otro.global_position)
