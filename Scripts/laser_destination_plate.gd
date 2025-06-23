extends LaserDestination

func _ready():
	material = mesh.get_surface_override_material(0)

func _process(delta):
	if active_this_frame:
		material.set_shader_parameter("albedo", Color("00fb83"))
		material.set_shader_parameter("emission", 5.0)
	else:
		material.set_shader_parameter("albedo", Color.WHITE)
		material.set_shader_parameter("emission", 0.0)
		
	if active_this_frame: emit_signal("valid_state")

	
	
