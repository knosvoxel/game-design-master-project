extends RigidBody3D
class_name Submarine

@onready var camera = $"Camera Pivot/Camera3D"
@onready var pivot = $"Camera Pivot"
@onready var player_root = $"Camera Pivot/PlayerRoot"

@export var acell := 100.0
@export var damping := 4.0
@export var rotation_strength := 0.01

# MOVEMENT
var movement_input := Vector2.ZERO
var y_rot_input := 0.0
var vertical_input := 0.0
var forward := Vector3.FORWARD
var rot_x := 0.0
var rot_y := 0.0

var player_seated := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	if not player_seated: return
	movement_input = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	).normalized()
		
	vertical_input = Input.get_action_strength("move_up") - Input.get_action_strength("move_down")

	y_rot_input = Input.get_action_strength("rotate_right") - Input.get_action_strength("rotate_left")
	
	rotate_object_local(Vector3(0, 1, 0), -y_rot_input * rotation_strength)
	
	var camera_basis = camera.global_transform.basis
	var forward = camera_basis.z.normalized()
	var right = camera_basis.x.normalized()
	
	var movement_dir = (right * movement_input.x + forward * movement_input.y).normalized()
	
	if movement_dir.length() > 0.0 or abs(vertical_input) > 0.0:
		var vertical_force = Vector3.UP * vertical_input
		var force = (movement_dir + vertical_force) * acell
		state.apply_central_force(force)
	
	var current_velocity = state.get_linear_velocity()
	var damp_factor = exp(-damping * state.get_step())
	
	state.set_linear_velocity(current_velocity * damp_factor)

func activate() -> void:
	player_seated = true
	
	camera.make_current()

func deactivate() -> void:
	player_seated = false
	
	%Player.global_position = player_root.global_position
	
	var cam_basis = camera.global_transform.basis
	
	%Player.sync_camera_rotation(cam_basis)
