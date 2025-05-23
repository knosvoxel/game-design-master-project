@tool
extends MeshInstance3D

func _ready() -> void:
	visible = true
	
	var screen_size : Vector2 = get_tree().root.size

	get_active_material(0).set_shader_parameter("screen_texture_size", screen_size)
