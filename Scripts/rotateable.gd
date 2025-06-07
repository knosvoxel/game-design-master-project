extends Interactable
class_name Rotateable

## rotation in degrees
@export var angle_addition := 90.0
## duration in seconds
@export var rotation_duration := 1.0
## if "locked" is true object can't rotate

var rotating := false

var current_angle := 0.0
var startoff_angle := 0.0
var target_angle := 0.0
var rotation_progress := 0.0

func _process(delta):
	if rotating:
		var current_progress = rotation_progress / rotation_duration
		current_angle = lerp(startoff_angle, target_angle, current_progress)
		
		mesh.rotation.y = current_angle
		
		# last step
		if current_angle >= target_angle:
			mesh.rotation.y = target_angle
			current_angle = target_angle
			rotating = false
			
		rotation_progress += delta

func interact():
	if not rotating and not locked:
		_start_rotation()

func _start_rotation():
	rotation_progress = 0.0
	
	var startoff_angle_deg = mesh.rotation_degrees.y
	var target_angle_deg = startoff_angle_deg + angle_addition
	
	startoff_angle = deg_to_rad(startoff_angle_deg)
	target_angle = deg_to_rad(target_angle_deg)
	
	rotating = true
