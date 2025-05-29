extends Node3D

@onready var pivot = %"Camera Pivot"

@export_range(0.0, 1.0) var mouse_sensitivity = 0.01
@export var tilt_limit = deg_to_rad(75)

func _unhandled_input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		pivot.rotation.x -= event.relative.y * mouse_sensitivity
		pivot.rotation.x = clampf(pivot.rotation.x, -tilt_limit, tilt_limit)
		pivot.rotation.y += -event.relative.x * mouse_sensitivity
