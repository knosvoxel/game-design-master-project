extends MeshInstance3D

@onready var mat = mesh.surface_get_material(0)

@export var associated_rotateable : Rotateable

func _process(delta):
	if associated_rotateable.correct_state:
		mat.set_shader_parameter("emission_strength", 1.0)
	else:
		mat.set_shader_parameter("emission_strength", 0.0)
	
