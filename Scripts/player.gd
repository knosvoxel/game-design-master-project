extends RigidBody3D

@onready var camera = $"Camera Pivot/Camera3D"
@onready var pivot = $"Camera Pivot"
@onready var raycast = $"Camera Pivot/RayCast3D"

@export var lookaround_speed := 0.1
@export var acell := 100.0
@export var damping := 4.0

var movement_input := Vector2.ZERO
var forward := Vector3.FORWARD
var rot_x := 0.0
var rot_y := 0.0

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	movement_input = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	).normalized()

	var camera_basis = camera.global_transform.basis
	var forward = camera_basis.z.normalized()
	var right = camera_basis.x.normalized()
	
	var movement_dir = (right * movement_input.x + forward * movement_input.y).normalized()
	
	if movement_dir.length() > 0:
		var force = movement_dir * acell
		state.apply_central_force(force)
		
	var current_velocity = state.get_linear_velocity()
	var damp_factor = exp(-damping * state.get_step())
	
	state.set_linear_velocity(current_velocity * damp_factor)
		
		
func _input(event) -> void:
	if event is InputEventMouseMotion:
		rot_x += event.relative.x * lookaround_speed
		rot_y += event.relative.y * lookaround_speed
		pivot.transform.basis = Basis()
		pivot.rotate_object_local(Vector3(0, 1, 0), -rot_x)
		pivot.rotate_object_local(Vector3(1, 0, 0), -rot_y)
	
