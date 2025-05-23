extends RigidBody3D
class_name Submarine

@onready var camera = %Camera3D
@onready var pivot = %"Camera Pivot"

@export_range(0.0, 1.0) var mouse_sensitivity = 0.01
@export var tilt_limit = deg_to_rad(75)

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

var closest_interactable : Interactable
var interactables_in_range : Array[Interactable]

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _process(delta):
	_find_closest_interactable()

func _unhandled_input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		pivot.rotation.x -= event.relative.y * mouse_sensitivity
		pivot.rotation.x = clampf(pivot.rotation.x, -tilt_limit, tilt_limit)
		pivot.rotation.y += -event.relative.x * mouse_sensitivity
		
	if event.is_action_pressed("interact"):
		if closest_interactable:
			closest_interactable.interact()


func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	movement_input = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	).normalized()
		
	vertical_input = Input.get_action_strength("move_up") - Input.get_action_strength("move_down")

	y_rot_input = Input.get_action_strength("rotate_right") - Input.get_action_strength("rotate_left")
	
	rotate_object_local(Vector3(0, 1, 0), -y_rot_input * rotation_strength)
	
	var basis = global_transform.basis
	var forward = -basis.x.normalized()
	var right = basis.z.normalized()
	
	var movement_dir = (right * movement_input.x + forward * movement_input.y).normalized()
	
	if movement_dir.length() > 0.0 or abs(vertical_input) > 0.0:
		var vertical_force = Vector3.UP * vertical_input
		var force = (movement_dir + vertical_force) * acell
		
		state.apply_central_force(force)
	
	var current_velocity = state.get_linear_velocity()
	var damp_factor = exp(-damping * state.get_step())
	
	state.set_linear_velocity(current_velocity * damp_factor)


func _find_closest_interactable() -> void:
	if interactables_in_range.is_empty(): closest_interactable = null
	var closest_dist = INF
	var closest_this_frame : Interactable
		
	for interactable : Interactable in interactables_in_range:
		var dist_to_interactable = interactable.global_position.distance_to(global_position)
		if dist_to_interactable < closest_dist:
			closest_dist = dist_to_interactable
			closest_this_frame = interactable
			
	closest_interactable = closest_this_frame


func _on_interaction_box_body_entered(body):
	if body is Interactable:
		interactables_in_range.append(body)


func _on_interaction_box_body_exited(body):
	if body is Interactable && interactables_in_range.has(body):
		interactables_in_range.erase(body)
