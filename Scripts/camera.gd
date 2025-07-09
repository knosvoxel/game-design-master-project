extends Node3D

@onready var spring_arm : SpringArm3D = $SpringArm3D
@onready var camera : Camera3D = $Camera3D
@onready var submarine = get_parent()

@export_range(0.0, 1.0) var mouse_sensitivity = 0.01
@export var tilt_limit = deg_to_rad(75)

@export var forward_offset := 5.0
@export var y_offset := 5.0

@export var movement_padding_distance := 1.0
@export var camera_movement_speed := 1.0

@export var stiffness := 10.0
@export var damping := 4.0
var velocity := Vector3.ZERO

@export var max_displacement := 20.0


func _ready():
	var pivot_offset = submarine.forward * forward_offset + Vector3(0.0, y_offset, 0.0)
	
	global_position = submarine.global_position + pivot_offset

func _physics_process(delta):
	var pivot_offset = submarine.global_position + submarine.global_transform.basis.x * forward_offset
	pivot_offset.y += y_offset

	var displacement = pivot_offset - global_position
	
	if displacement.length() > max_displacement:
		displacement = displacement.normalized() * max_displacement
	
	var spring_force = displacement * stiffness
	var damping_force = -velocity * damping

	var force = spring_force + damping_force
	velocity += force * delta
	global_position += velocity * delta
			
			
func _unhandled_input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotation.x -= event.relative.y * mouse_sensitivity
		rotation.x = clampf(rotation.x, -tilt_limit, tilt_limit)
		rotation.y += -event.relative.x * mouse_sensitivity
