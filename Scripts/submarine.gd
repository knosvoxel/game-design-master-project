extends RigidBody3D
class_name Submarine

@onready var cam_pivot = %"Camera Pivot"
@onready var beam = $TractorBeam
@onready var holding_position = $TractorBeam/HoldingPosition

@export var acell := 100.0
@export var damping := 4.0
@export var rotation_strength := 0.01

@export var beam_travel_speed = 1.0
@export var liftable_distance_tolerance = 0.5

@export var lights : Array[SpotLight3D]
var current_light_state = 0

# MOVEMENT
var movement_input := 0.0
var y_rot_input := 0.0
var vertical_input := 0.0
var forward := Vector3.FORWARD
var rot_x := 0.0
var rot_y := 0.0

var closest_interactable : Interactable
var interactables_in_range : Array[Interactable]

var interact_held := false
var liftable_on_beam := false
var held_liftable : Liftable

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	for light in lights:
		light.visible = false
	
	beam.visible = false


func _process(delta):
	cam_pivot.global_position = global_position
	
	_find_closest_interactable()
	
	_update_beam_state()
	
	if liftable_on_beam and held_liftable:
		var to_target = holding_position.global_position - held_liftable.global_position
		var distance = to_target.length()
		
		if distance < liftable_distance_tolerance:
			# Lock it in place
			held_liftable.linear_velocity = Vector3.ZERO
			held_liftable.angular_velocity = Vector3.ZERO
			held_liftable.global_position = holding_position.global_position
		else:
			var force = to_target.normalized() * beam_travel_speed
			#held_liftable.apply_central_force(force)
			held_liftable.global_position += force

func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interact_held = true
		
		if closest_interactable:
			_interact(closest_interactable)
			closest_interactable.interact()
	
	if event.is_action_released("interact"):
		interact_held = false
		
		if held_liftable:
			liftable_on_beam = false
			held_liftable.let_go()
			held_liftable = null
			
	if event.is_action_pressed("light_switch"):
		if current_light_state - 1 != -1:
			lights[current_light_state - 1].visible = false
		
		var new_light_state = (current_light_state + 1) % (lights.size() + 1)
		current_light_state = new_light_state
		
		if current_light_state - 1 != -1:
			lights[current_light_state - 1].visible = true


func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	movement_input = Input.get_action_strength("move_forward") - Input.get_action_strength("move_backward")
		
	vertical_input = Input.get_action_strength("move_up") - Input.get_action_strength("move_down")

	y_rot_input = Input.get_action_strength("rotate_right") - Input.get_action_strength("rotate_left")
	
	rotate_object_local(Vector3(0, 1, 0), -y_rot_input * rotation_strength)
	
	var basis = global_transform.basis
	var forward = basis.x.normalized()
	
	var movement_dir = (forward * movement_input).normalized()
	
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

func _interact(interactable : Interactable) -> void:
	if interactable is Liftable:
		held_liftable = interactable
		liftable_on_beam = true
		interactable.lifted()

func _update_beam_state():
	if interact_held && liftable_on_beam:
		beam.visible = true
	
		beam.update_beam(held_liftable)
	else:
		beam.visible = false
		

func _on_interaction_box_body_entered(body):
	if body is Interactable:
		interactables_in_range.append(body)


func _on_interaction_box_body_exited(body):
	if body is Interactable && interactables_in_range.has(body):
		if body == held_liftable:
			held_liftable = null
			liftable_on_beam = false
		
		interactables_in_range.erase(body)
