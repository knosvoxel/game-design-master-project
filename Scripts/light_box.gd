extends MeshInstance3D

@export var light_mat_on : ShaderMaterial
@export var light_mat_off : StandardMaterial3D

var light_mat_on_local : ShaderMaterial
var light_mat_off_local : StandardMaterial3D

@export var start_enabled := false

func _ready():
	light_mat_on_local = light_mat_on.duplicate()
	light_mat_off_local = light_mat_off.duplicate()
	
	if start_enabled:
		enable_light()
	else:
		disable_light()

func enable_light():
	mesh.surface_set_material(0, light_mat_on_local)

func disable_light():
	mesh.surface_set_material(0, light_mat_off_local)
