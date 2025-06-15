extends Node3D

@onready var stencil_viewport : SubViewport = $HighlightOutlines/StencilViewport
@onready var stencil_camera : Camera3D = $HighlightOutlines/StencilViewport/Camera3D
@onready var stencil_rect : ColorRect = $HighlightOutlines/OutlineStencil

func _process(_delta : float) -> void:
	var viewport := get_viewport()
	var current_camera := viewport.get_camera_3d()

	if stencil_viewport.size != viewport.size:
		stencil_viewport.size = viewport.size

	if current_camera:
		stencil_camera.fov = current_camera.fov
		stencil_camera.global_transform = current_camera.global_transform
