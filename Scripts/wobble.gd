extends CanvasItem

func _ready() -> void:
	#visible = true
	
	var screen_size : Vector2 = get_tree().root.size

	material.set_shader_parameter("screen_texture_size", screen_size)
