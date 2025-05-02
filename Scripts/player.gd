extends RigidBody3D
class_name Player

@onready var camera = $"Camera Pivot/Camera3D"
@onready var pivot = $"Camera Pivot"
@onready var raycast = $"Camera Pivot/RayCast3D"

@export var lookaround_speed := 0.1
@export var acell := 100.0
@export var damping := 4.0

# MOVEMENT
var movement_input := Vector2.ZERO
var vertical_input := 0.0
var forward := Vector3.FORWARD
var rot_x := 0.0
var rot_y := 0.0

# SUBMARINE INTERACTION
var sub_chair_in_range := false
var seated := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		rot_x += event.relative.x * lookaround_speed
		rot_y += event.relative.y * lookaround_speed
		
		if rot_y > 1.5: rot_y = 1.5
		if rot_y < -1.5: rot_y = -1.5
		pivot.transform.basis = Basis()
		pivot.rotate_object_local(Vector3(0, 1, 0), -rot_x)
		pivot.rotate_object_local(Vector3(1, 0, 0), -rot_y)
	
	if event.is_action_pressed("interact") and sub_chair_in_range and not seated:
		seated = true
		sleeping = true
		
		%Submarine.activate()
	
	if event.is_action_pressed("cancel") and seated:
		seated = false
		sleeping = false
		
		%Submarine.deactivate()


func _physics_process(delta : float) -> void:
	if raycast.is_colliding():
		var detected = raycast.get_collider()
		
		if detected.is_in_group("Chair") and not seated:
			sub_chair_in_range = true
		else:
			sub_chair_in_range = false
			

func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	movement_input = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	).normalized()
	
	vertical_input = Input.get_action_strength("move_up") - Input.get_action_strength("move_down")

	var camera_basis = camera.global_transform.basis
	var forward = camera_basis.z.normalized()
	var right = camera_basis.x.normalized()
	
	var movement_dir = (right * movement_input.x + forward * movement_input.y).normalized()
	
	if movement_dir.length() > 0.0 or abs(vertical_input) > 0.01:
		var vertical_force = Vector3.UP * vertical_input
		var force = (movement_dir + vertical_force) * acell
		state.apply_central_force(force)
	
	var current_velocity = state.get_linear_velocity()
	var damp_factor = exp(-damping * state.get_step())
	
	state.set_linear_velocity(current_velocity * damp_factor)

func sync_camera_rotation(basis : Basis):
	var euler = basis.get_euler()
	
	rot_x = -euler.y
	rot_y = -euler.x
	
	pivot.transform.basis = Basis()
	pivot.rotate_object_local(Vector3(0, 1, 0), -rot_x)
	pivot.rotate_object_local(Vector3(1, 0, 0), -rot_y)
	
	camera.make_current()
