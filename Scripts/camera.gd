extends Node3D

@onready var spring_arm : SpringArm3D = $SpringArm3D
@onready var camera : Camera3D = $Camera3D
@onready var submarine = get_parent()

@export_range(0.0, 1.0) var mouse_sensitivity = 0.01
@export var tilt_limit = deg_to_rad(75)
@export var scroll_add_amount := 0.1

## Spring arm maximum length
@export var spring_arm_max := 20.0
## Spring arm minimum length
@export var spring_arm_min := 5.0

@export var forward_offset := 5.0
@export var y_offset := 5.0

@export var movement_padding_distance := 1.0
@export var camera_movement_speed := 1.0

var screen_center := Vector2.ZERO

func _ready():
	var pivot_offset = submarine.forward * forward_offset + Vector3(0.0, y_offset, 0.0)
	
	screen_center = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"),
								ProjectSettings.get_setting("display/window/size/viewport_height")) / 2.0
	
	global_position = submarine.global_position + pivot_offset
	


func _physics_process(delta):
	var pivot_offset = submarine.forward * forward_offset + Vector3(0.0, y_offset, 0.0)
	
	var submarine_unprojected : Vector2 = camera.unproject_position(submarine.global_position)
	
	
	if screen_center.distance_to(submarine_unprojected) >= movement_padding_distance:
		global_position = lerp(global_position, submarine.global_position + pivot_offset, delta * camera_movement_speed)


#func _process(delta):
	#if Input.is_action_just_released("MWU"):
		#if spring_arm.spring_length > spring_arm_min:
			#spring_arm.spring_length -= scroll_add_amount
	#if Input.is_action_just_released("MWD"):
		#if spring_arm.spring_length < spring_arm_max:
			#spring_arm.spring_length += scroll_add_amount
			
			
func _unhandled_input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotation.x -= event.relative.y * mouse_sensitivity
		rotation.x = clampf(rotation.x, -tilt_limit, tilt_limit)
		rotation.y += -event.relative.x * mouse_sensitivity
