extends RigidBody3D
class_name Submarine

signal update_interaction_box(visible : bool, text : String)

@onready var cam_pivot = $"Camera Pivot"
@onready var beam = $TractorBeam
@onready var holding_position = $HoldingPosition

@onready var propeller_1 = $Mesh/Sphere_001
@onready var propeller_2 = $Mesh/Sphere_002
@onready var propeller_particles : GPUParticles3D = $PropellerParticles

@onready var camera : Camera3D = $"Camera Pivot/Camera3D"

@onready var spotlight : SpotLight3D = $Lights/WhiteLight
@onready var light_cone : MeshInstance3D = $Lights/LightConeWhite
var light_cone_mat : ShaderMaterial
@onready var light_box : LightBox = $Lights/LightBoxWhite
var first_input := false
var random_value := 0.0
@export var flicker_duration := 2.0
var flicker_progress := 0.0
var flicker_done := false

@onready var generator_power_up_sound : AudioStreamPlayer3D = $GeneratorPowerUp
@onready var collision_sound : AudioStreamPlayer3D = $CollisionSound

var propeller_speed := 0.0
@export var propeller_speed_scale := 1.0

@export var acell := 100.0
@export var sprinting_bonus := 2.0
@export var sprinting_rotation_divide := 1.0
@export var damping := 4.0
@export var rotation_strength := 0.01

@export var button_prompt_offset := Vector3.ZERO

var z_rot_target := 0.0
var rot_mult := 0.0
@export var min_z_rot := -1.0
@export var max_z_rot := 1.0
@export var z_rot_scalar := 0.2
@export var z_rot_lerp_speed := 1.0

# MOVEMENT
var movement_input := 0.0
var y_rot_input := 0.0
var vertical_input := 0.0
var forward := Vector3.FORWARD
var rot_x := 0.0
var rot_y := 0.0
var steer_mult = 1.0
var is_reversing := false
var current_speed_addition := 1.0

var closest_object : CollisionObject3D
var closest_placement_area : PlacementArea
var objects_in_range : Array[CollisionObject3D]

var held_liftable : Liftable
var starting_pos_lift : Vector3
var starting_rot_lift : Vector3
var lift_progress := 0.0
@export var lift_duration := 1.0

@onready var rotation_last_frame = global_rotation

var sprinting := false

var stream_addition := Vector3.ZERO

var collision_sound_played := false

func _ready():
	#Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	beam.visible = false
	emit_signal("update_interaction_box", false, "Interact")
	
	light_cone_mat = light_cone.mesh.surface_get_material(0)
	
	_disable_light()


func _process(delta):
	if first_input and not flicker_done:
		if flicker_progress < flicker_duration:
			_flicker_light()
			flicker_progress += delta
		else:
			flicker_done = true
			_enable_light()


func _physics_process(delta):
	rotation.z = lerp(rotation.z, z_rot_target, z_rot_lerp_speed * delta)

	_find_closest_object()
	
	if held_liftable:
		beam.update_beam(held_liftable)
		
		var rotation_change_since_last_frame = rotation_last_frame - global_rotation
		
		held_liftable.global_rotation -= rotation_change_since_last_frame
		
		var lift_state = lift_progress / lift_duration
		if lift_state <= 1.0:
			held_liftable.expected_position = lerp(starting_pos_lift, holding_position.global_position, lift_state)
		else:
			held_liftable.expected_position = holding_position.global_position
	
		lift_progress += delta
		
	rotation_last_frame = global_rotation


func _unhandled_input(event : InputEvent) -> void:
	if Global.ui_popup_visible: return
	if !first_input:
		if event.is_action_pressed("move_forward") or event.is_action_pressed("move_backward") or \
		event.is_action_pressed("move_up") or event.is_action_pressed("move_down") or \
		event.is_action_pressed("rotate_left") or event.is_action_pressed("rotate_right"):
			generator_power_up_sound.play()
			var tween := create_tween()
			tween.tween_property(generator_power_up_sound, "volume_db", -50.0, 10.0)
			
			first_input = true
			
	
	if event.is_action_pressed("interact"):
		_interact()
	
	if event.is_action_pressed("sprint"):
		sprinting = true
	if event.is_action_released("sprint"):
		sprinting = false


func _integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	if Global.ui_popup_visible: return
	movement_input = Input.get_action_strength("move_forward") - Input.get_action_strength("move_backward")
		
	vertical_input = Input.get_action_strength("move_up") - Input.get_action_strength("move_down")

	y_rot_input = Input.get_action_strength("rotate_right") - Input.get_action_strength("rotate_left")
	
	# Handle steer multiplier logic
	if movement_input < 0.0:
		steer_mult = -1.0
		is_reversing = true
	else:
		steer_mult = 1.0
		is_reversing = false
	
	rot_mult = move_toward(rot_mult, steer_mult, z_rot_lerp_speed * state.get_step())
	
	rotate_object_local(Vector3(0, 1, 0), -y_rot_input * rotation_strength * steer_mult)
	
	var basis = global_transform.basis
	forward = basis.x.normalized()
	
	var movement_dir = (forward * movement_input).normalized()
	
	var force = Vector3.ZERO
	
	if movement_dir.length() > 0.0 or abs(vertical_input) > 0.0:
		var vertical_force = Vector3.UP * vertical_input
		force = (movement_dir + vertical_force) * acell
		if sprinting:
			force *= sprinting_bonus
		
	state.apply_central_force(force + stream_addition)
	
	var damp_factor = exp(-damping * state.get_step())
	
	var current_velocity = state.get_linear_velocity()
	current_velocity *= damp_factor
	
	if sprinting:
		current_velocity.y *= damp_factor

	state.set_linear_velocity(current_velocity)
	
	var target_sprint_addition = sprinting_rotation_divide if sprinting else 1.0
	current_speed_addition = lerp(current_speed_addition, target_sprint_addition, 5.0 * get_process_delta_time())
	
	propeller_1.rotation_degrees.z = fmod((propeller_1.rotation_degrees.z + Vector2(current_velocity.x, current_velocity.z).length_squared() \
		* damp_factor * propeller_speed_scale * steer_mult * current_speed_addition), 360.0)
	propeller_2.rotation_degrees.z = fmod((propeller_2.rotation_degrees.z + Vector2(current_velocity.x, current_velocity.z).length_squared() \
		* damp_factor * propeller_speed_scale * steer_mult * current_speed_addition), 360.0)

	propeller_particles.amount_ratio = current_velocity.length()
	
	z_rot_target = clamp(current_velocity.y * z_rot_scalar * rot_mult, min_z_rot, max_z_rot)
	
	var contact_count = state.get_contact_count()
	if contact_count > 0 and not collision_sound_played:
		var contact_position = state.get_contact_collider_position(0)
		
		collision_sound.global_position = contact_position
		collision_sound.play()
		collision_sound_played = true
	elif contact_count == 0:
		collision_sound_played = false


func _find_closest_object() -> void:
	if closest_object:
		closest_object.mesh.set_layer_mask_value(6, false)
	if closest_placement_area:
		closest_placement_area.mesh.set_layer_mask_value(6, false)

	closest_object = null
	closest_placement_area = null
	emit_signal("update_interaction_box", false, "Interact")
	
	if objects_in_range.is_empty(): return
	
	var closest_dist = INF
	var closest_placement_dist = INF
	var closest_this_frame : CollisionObject3D
	var closest_placement_area_this_frame : PlacementArea
		
	for object : CollisionObject3D in objects_in_range:
		var dist_to_interactable = object.global_position.distance_to(global_position)
		if dist_to_interactable < closest_dist && object is not PlacementArea:
			closest_dist = dist_to_interactable
			closest_this_frame = object
		if object is PlacementArea && dist_to_interactable < closest_placement_dist:
			closest_placement_dist = dist_to_interactable
			closest_placement_area_this_frame = object
	
	if closest_this_frame:
		closest_object = closest_this_frame
	if closest_placement_area_this_frame:
		closest_placement_area = closest_placement_area_this_frame
	
	if held_liftable:
		if closest_placement_area && closest_placement_area.placeable_objects.has(held_liftable):
			closest_placement_area.mesh.set_layer_mask_value(6, true)
			emit_signal("update_interaction_box", true, "Place object")
		else:
			held_liftable.mesh.set_layer_mask_value(6, true)
			emit_signal("update_interaction_box", true, "Let go of object")
			return
	elif closest_object:
		closest_object.mesh.set_layer_mask_value(6, true)
		emit_signal("update_interaction_box", true, "Interact")
 

func _interact() -> void:
	# Liftables
	if held_liftable:
		if closest_placement_area && closest_placement_area.placeable_objects.has(held_liftable):
			closest_placement_area.place_object(held_liftable)
		held_liftable.let_go()
		held_liftable = null
		beam.visible = false

		return
	if closest_object is Liftable and closest_object.locked == false:
		held_liftable = closest_object
		starting_pos_lift = closest_object.global_position
		starting_rot_lift = closest_object.rotation
		lift_progress = 0.0
		closest_object.lifted()
		closest_object.expected_position = starting_pos_lift
		beam.update_beam(closest_object)
		beam.visible = true
	# Interactables
	else:
		if closest_object: closest_object.interact()


func _on_interaction_box_body_entered(body):
	if body.is_in_group("Interactable"):
		objects_in_range.append(body)


func _on_interaction_box_body_exited(body):
	if body.is_in_group("Interactable") && objects_in_range.has(body):
		objects_in_range.erase(body)


func _flicker_light():
	var new_lerped_value = lerp(spotlight.light_energy, random_value, 0.3)
	
	spotlight.light_energy = new_lerped_value
	light_cone_mat.set_shader_parameter("alpha", new_lerped_value / 100.0)
	light_box.set_emissive_strength(new_lerped_value)


func _on_flicker_timer_timeout():
	random_value = randf_range(0, 5)

func _disable_light():
	spotlight.light_energy = 0.0
	light_cone_mat.set_shader_parameter("alpha", 0.0)
	light_box.set_emissive_strength(0.0)

func _enable_light():
	spotlight.light_energy = 5.0
	light_cone_mat.set_shader_parameter("alpha", 0.05)
	light_box.set_emissive_strength(5.0)


#func _on_light_cone_area_body_entered(body):
	#if body is LightCrystal and body.placed_in_area:
		#body.enable_laser()
#
#
#func _on_light_cone_area_body_exited(body):
	#if body is LightCrystal and body.placed_in_area:
		#body.disable_laser()
