extends Rotateable
class_name statue_rotateable

@export var particles : GPUParticles3D

func _process(delta: float) -> void:
	super._process(delta)
	if current_rotation_state == expected_rotation_state:
		particles.emitting = false
		
