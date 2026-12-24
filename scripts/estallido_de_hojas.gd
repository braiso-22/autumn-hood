class_name EstallidoDeHojas
extends CPUParticles3D
## Hojas secas que saltan de golpe y caen despacio, con su sonido y algún trozo suelto de lo que se deshace.
## Son las mismas hojas que las del suelo.

signal acabado

@export var sonido: AudioStreamPlayer3D
## Cuánto de lo que llevaba lo que se deshace se llevan las hojas.
@export_range(0.0, 1.0, 0.05) var inercia := 0.1
@export_group("Trozos")
## Cómo saltan los trozos. De aquí sale un estallido por cada forma. No pueden durar más que las hojas.
@export var trozos: CPUParticles3D
## Mallas centradas y de 1 m de largo como mucho; el tamaño lo pone la escala de los trozos.
@export var formas: Array[Mesh] = []
## Cuántos salen de cada forma, al azar: mínimo y máximo.
@export var de_cada_forma := Vector2i(1, 3)


func _ready() -> void:
	mesh = Hojarasca.crear_hoja()
	emitting = false


func soltar(velocidad: Vector3) -> void:
	for forma in formas:
		var estallido: CPUParticles3D = trozos.duplicate()
		estallido.mesh = forma
		estallido.amount = randi_range(de_cada_forma.x, de_cada_forma.y)
		add_child(estallido)
		_lanzar(estallido, velocidad)
	_lanzar(self, velocidad)
	sonido.play()
	await finished
	if sonido.playing:
		await sonido.finished
	acabado.emit()


func _lanzar(estallido: CPUParticles3D, velocidad: Vector3) -> void:
	var empuje := Vector3.UP * estallido.initial_velocity_max + velocidad * inercia
	estallido.direction = empuje.normalized()
	estallido.initial_velocity_min *= empuje.length() / estallido.initial_velocity_max
	estallido.initial_velocity_max = empuje.length()
	estallido.emitting = true
