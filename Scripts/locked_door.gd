extends Examinable

@onready var door_left : StaticBody3D = $left_door
@onready var door_right : StaticBody3D = $right_door
@onready var gate_opening_sound : AudioStreamPlayer3D = $GateOpeningSound

@onready var key_mesh : MeshInstance3D = $"left_door/Door Left/key"

@onready var door_opening_particles : GPUParticles3D = $"DoorOpeningParticles"
@onready var particles_left : GPUParticles3D = $left_door/GPUParticles3D
@onready var particles_right : GPUParticles3D = $right_door/GPUParticles3D

## rotation in degrees
@export var angle_addition := 90.0
## duration in seconds
@export_range(0.0, 8.4) var rotation_duration := 8.4

var rotation_happened := false
var rotating := false

var current_angle_left := 0.0
var current_angle_right := 0.0

var startoff_angle_left := 0.0
var startoff_angle_right := 0.0

var target_angle_left := 0.0
var target_angle_right := 0.0

var rotation_progress := 0.0

var cooldown_progress := 0.5
var interact_cooldown := 0.5
var can_interact := true

func _process(delta):
	if rotating:
		var current_progress = rotation_progress / rotation_duration
		current_angle_left = lerp(startoff_angle_left, target_angle_left, current_progress)
		current_angle_right = lerp(startoff_angle_right, target_angle_right, current_progress)
		
		door_left.rotation.y = current_angle_left
		door_right.rotation.y = current_angle_right
		
		# last step
		if current_angle_left <= target_angle_left:
			door_left.rotation.y = target_angle_left
			current_angle_left = target_angle_left
			particles_left.emitting = false
		
		if current_angle_right >= target_angle_right:
			door_right.rotation.y = target_angle_right
			current_angle_right = target_angle_right
			particles_right.emitting = false
			
		if current_angle_left <= target_angle_left && \
		current_angle_right >= target_angle_right:
			rotating = false
			rotation_happened = true
			
		rotation_progress += delta
	
	# inefficient
	if cooldown_progress <= interact_cooldown:
		cooldown_progress += delta
	else:
		can_interact = true

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		print("a")
		Global.ui_popup_visible = false
		
		popup_visible = false
		popup_nodes_instance.visible = false
		submarine_camera.current = true

		cooldown_progress = 0.0
		can_interact = false

func interact():
	if !can_interact: return;
	if !Global.key_completed:
		print("b")
		unlock_camera.current = true
		_enable_ui_popup()
	else:
		open_doors()

# called from outside
func open_doors():
	if rotation_happened: return
	if !Global.key_completed: return
	
	disable_collision()
	set_collision_layer_value(4, false)
	key_mesh.visible = true
	
	Global.key_used()
	
	door_opening_particles.emitting = true
	particles_left.emitting = true
	particles_right.emitting = true
	
	rotation_happened = true
	rotation_progress = 0.0
	
	var startoff_angle_left_deg = door_left.rotation_degrees.y
	var startoff_angle_right_deg = door_right.rotation_degrees.y
	var target_angle_left_deg = startoff_angle_left_deg - angle_addition
	var target_angle_right_deg = startoff_angle_right_deg + angle_addition
	
	startoff_angle_left = deg_to_rad(startoff_angle_left_deg)
	startoff_angle_right = deg_to_rad(startoff_angle_right_deg)
	target_angle_left = deg_to_rad(target_angle_left_deg)
	target_angle_right = deg_to_rad(target_angle_right_deg)
	
	gate_opening_sound.play()
	var tween := create_tween()
	tween.tween_property(gate_opening_sound, "volume_db", -10.0, rotation_duration)
	
	rotating = true
