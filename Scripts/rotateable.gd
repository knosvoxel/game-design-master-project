extends Interactable
class_name Rotateable

signal correct_rotation_hit

## rotation in degrees
@export var rotation_state_amount := 4
## duration in seconds
@export var rotation_duration := 1.0

var rotating := false

var current_rotation_state := 0
@export var startoff_rotation_state := 0
@export var expected_rotation_state := 0

var correct_state := false

var rotation_progress := 0.0

var rotation_deg_per_state := 0.0

var startoff_angle := 0.0
var target_angle := 0.0
var current_angle := 0.0

var initial_rotation

func _ready():
	super._ready()
	
	current_rotation_state = startoff_rotation_state
	if current_rotation_state == expected_rotation_state:
		correct_state = true
	
	initial_rotation = rotation.y
	
	print(initial_rotation)
	
	rotation.y = initial_rotation + deg_to_rad(current_rotation_state * rotation_deg_per_state)
	
	rotation_deg_per_state = 360.0 / float(rotation_state_amount)

func _process(delta):
	if rotating:
		var current_progress = rotation_progress / rotation_duration
		current_angle = lerp(startoff_angle, target_angle, current_progress)
		rotation.y = current_angle
		
		# last step
		if current_angle >= target_angle:
			rotation.y = target_angle
			current_angle = target_angle
			rotating = false
			current_rotation_state = (current_rotation_state + 1) % rotation_state_amount
			if current_rotation_state == expected_rotation_state:
				correct_state = true
				emit_signal("correct_rotation_hit")
			else:
				correct_state = false
				
			
		rotation_progress += delta

func interact():
	if not rotating and not locked:
		_start_rotation()

func _start_rotation():
	rotation_progress = 0.0
	
	var startoff_angle_deg = initial_rotation + rotation_deg_per_state * float(current_rotation_state)
	var target_angle_deg = startoff_angle_deg + rotation_deg_per_state
	
	startoff_angle = deg_to_rad(startoff_angle_deg)
	target_angle = deg_to_rad(target_angle_deg)
	
	rotating = true

# required for rotateable statue
func reapply_settings(rotation_state_amount, rotation_duration, startoff_rotation_state, expected_rotation_state):
	self.rotation_state_amount = rotation_state_amount
	self.rotation_duration = rotation_duration
	self.startoff_rotation_state = startoff_rotation_state
	self.expected_rotation_state = expected_rotation_state
	
	current_rotation_state = startoff_rotation_state
	if current_rotation_state == expected_rotation_state:
		correct_state = true
	else:
		correct_state = false
	
	rotation.y = initial_rotation + deg_to_rad(current_rotation_state * rotation_deg_per_state)
	
	rotation_deg_per_state = 360.0 / float(rotation_state_amount)
