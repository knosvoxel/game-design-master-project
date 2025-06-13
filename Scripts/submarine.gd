extends RigidBody3D
class_name Submarine

@onready var cam_pivot = %"Camera Pivot"
@onready var beam = $TractorBeam
@onready var holding_position = $HoldingPosition
@onready var button_prompt = $"../ButtonPrompt"

@export var acell := 100.0
@export var damping := 4.0
@export var rotation_strength := 0.01

@export var beam_travel_speed = 1.0
@export var liftable_distance_tolerance = 0.5

@export var lights : Array[SpotLight3D]
@export var light_cones : Array[MeshInstance3D]
@export var unlocked_lights : Array[SpotLight3D]
var current_light_state = 0

@export var button_prompt_offset := Vector3.ZERO

# MOVEMENT
var movement_input := 0.0
var y_rot_input := 0.0
var vertical_input := 0.0
var forward := Vector3.FORWARD
var rot_x := 0.0
var rot_y := 0.0
var steer_mult = 1.0

var closest_interactable : Interactable
var interactables_in_range : Array[Interactable]

#var interact_held := false
#var liftable_on_beam := false
var held_liftable : Liftable
var starting_pos_lift 
var starting_rot_lift
var lift_progress = 0.0
@export var lift_duration := 1.0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	for light in lights:
		light.visible = false
	
	for light_cone in light_cones:
		light_cone.visible = false
	
	beam.visible = false
	button_prompt.visible = false


func _process(delta):
	cam_pivot.global_position = global_position
	
	_find_closest_interactable()
	
	if held_liftable:
		beam.update_beam(held_liftable)
		
		var lift_state = lift_progress / lift_duration
		if lift_state <= 1.0:
			held_liftable.global_position = lerp(starting_pos_lift, holding_position.global_position, lift_state)
			held_liftable.rotation = lerp(starting_rot_lift, held_liftable.rotation, lift_state)
		else:
			held_liftable.global_position = holding_position.global_position
		held_liftable.rotation = rotation
	
		lift_progress += delta
		
		button_prompt.visible = false


func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_interact()
			
	if event.is_action_pressed("light_switch"):
		if current_light_state - 1 != -1:
			unlocked_lights[current_light_state - 1].visible = false
			light_cones[current_light_state - 1].visible = false
		
		var new_light_state = (current_light_state + 1) % (unlocked_lights.size() + 1)
		current_light_state = new_light_state
		
		if current_light_state - 1 != -1:
			unlocked_lights[current_light_state - 1].visible = true
			light_cones[current_light_state - 1].visible = true


func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	movement_input = Input.get_action_strength("move_forward") - Input.get_action_strength("move_backward")
		
	vertical_input = Input.get_action_strength("move_up") - Input.get_action_strength("move_down")

	y_rot_input = Input.get_action_strength("rotate_right") - Input.get_action_strength("rotate_left")
	
	if movement_input < 0.0:
		steer_mult = -1.0
	if movement_input >= 0.0:
		steer_mult = 1.0
	
	rotate_object_local(Vector3(0, 1, 0), -y_rot_input * rotation_strength * steer_mult)
	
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
	if held_liftable: return
	if closest_interactable:
		closest_interactable.mesh.set_layer_mask_value(6, false)
		closest_interactable = null
		button_prompt.visible = false
	
	if interactables_in_range.is_empty(): return
	
	var closest_dist = INF
	var closest_this_frame : Interactable
		
	for interactable : Interactable in interactables_in_range:
		var dist_to_interactable = interactable.global_position.distance_to(global_position)
		if dist_to_interactable < closest_dist:
			closest_dist = dist_to_interactable
			closest_this_frame = interactable
			
	if closest_this_frame:
		closest_interactable = closest_this_frame
		closest_interactable.mesh.set_layer_mask_value(6, true)
		button_prompt.visible = true
		button_prompt.global_position = closest_interactable.global_position + button_prompt_offset

func _interact() -> void:
	if !closest_interactable: return
	
	# Liftables
	if held_liftable:
		held_liftable.let_go()
		held_liftable = null
		beam.visible = false
		return
	if closest_interactable is Liftable and closest_interactable.locked == false:
		held_liftable = closest_interactable
		starting_pos_lift = closest_interactable.global_position
		starting_rot_lift = closest_interactable.rotation
		lift_progress = 0.0
		closest_interactable.interact()
		closest_interactable.lifted()
		beam.update_beam(closest_interactable)
		beam.visible = true
	# Interactables
	else:
		closest_interactable.interact()


func _on_interaction_box_body_entered(body):
	if body is Interactable:
		interactables_in_range.append(body)


func _on_interaction_box_body_exited(body):
	if body is Interactable && interactables_in_range.has(body):
		interactables_in_range.erase(body)

func unlock_lens(type : Unlocks.LensType):
	unlocked_lights.push_back(lights[int(type) + 1])
