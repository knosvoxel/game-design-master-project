extends Node3D

@onready var pivot = %"Camera Pivot"
@onready var spring_arm : SpringArm3D = $SpringArm3D

@export_range(0.0, 1.0) var mouse_sensitivity = 0.01
@export var tilt_limit = deg_to_rad(75)
@export var scroll_add_amount := 0.1

## Spring arm maximum length
@export var spring_arm_max := 20.0
## Spring arm minimum length
@export var spring_arm_min := 5.0


#func _process(delta):
	#if Input.is_action_just_released("MWU"):
		#if spring_arm.spring_length > spring_arm_min:
			#spring_arm.spring_length -= scroll_add_amount
	#if Input.is_action_just_released("MWD"):
		#if spring_arm.spring_length < spring_arm_max:
			#spring_arm.spring_length += scroll_add_amount
			
			
func _unhandled_input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		pivot.rotation.x -= event.relative.y * mouse_sensitivity
		pivot.rotation.x = clampf(pivot.rotation.x, -tilt_limit, tilt_limit)
		pivot.rotation.y += -event.relative.x * mouse_sensitivity
