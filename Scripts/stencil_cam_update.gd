extends Node3D

@onready var stencil_viewport : SubViewport = $HighlightOutlines/StencilViewport
@onready var stencil_camera : Camera3D = $HighlightOutlines/StencilViewport/Camera3D
@onready var stencil_rect : ColorRect = $HighlightOutlines/OutlineStencil

@onready var base_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var base_height = ProjectSettings.get_setting("display/window/size/viewport_height")

func _ready():
	$UnderwaterFog.visible = true

func _process(_delta : float) -> void:
	var viewport := get_viewport()
	var current_camera := viewport.get_camera_3d()

	if stencil_viewport.size != viewport.size:
		var screen_size = viewport.size
		var scale_factor = min(screen_size.x / base_width, screen_size.y / base_height)
		
		var scaled_size = Vector2(base_width, base_height) * scale_factor
		
		stencil_viewport.size = scaled_size

	if current_camera:
		stencil_camera.fov = current_camera.fov
		stencil_camera.global_transform = current_camera.global_transform


func _on_ui_start_game():
	$WobblePixelation.visible = true

func _on_ui_start_prologue():
	$WobblePixelation.visible = false
