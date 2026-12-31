class_name Chapuzon
extends Node3D
## Las gotas y el ruido de algo que cae al agua. Se quita solo.

@export var gotas: CPUParticles3D
@export var ruido: AudioStreamPlayer3D
@export var onda: MeshInstance3D


## Con 1, lo que salpica una persona.
func salpicar(cuanto: float) -> void:
	gotas.scale_amount_min *= cuanto
	gotas.scale_amount_max *= cuanto
	gotas.initial_velocity_max *= sqrt(cuanto)
	gotas.emitting = true
	ruido.pitch_scale = randf_range(0.95, 1.05) / sqrt(cuanto)
	ruido.volume_linear *= cuanto
	ruido.play()
	var pintura: StandardMaterial3D = onda.material_override.duplicate()
	onda.material_override = pintura
	var paso := create_tween().set_parallel()
	paso.tween_property(onda, ^"scale", Vector3(2.6, 1.0, 2.6) * cuanto, 1.1).from(Vector3(0.3, 1.0, 0.3)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	paso.tween_property(pintura, ^"albedo_color:a", 0.0, 1.1)
	paso.chain().tween_interval(1.0)
	paso.chain().tween_callback(queue_free)
