extends MeshInstance3D
class_name LightBox

@export var light_mat : ShaderMaterial
var light_mat_local : ShaderMaterial

@export var start_enabled := false

func _ready():
	light_mat_local = light_mat.duplicate()
	mesh.surface_set_material(0, light_mat_local)

	if start_enabled:
		set_emissive_strength(5.0)
	else:
		set_emissive_strength(0.0)

func set_emissive_strength(strength):
	light_mat_local.set_shader_parameter("emissive_strength", strength)
