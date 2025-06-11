extends Node3D

@onready var mesh = $fence_gate
@export var connected_button : InteractableButton

## rotation in degrees
@export var angle_addition := 90.0
## duration in seconds
@export var rotation_duration := 1.0

var rotation_happened := false
var rotating := false

var current_angle := 0.0
var startoff_angle := 0.0
var target_angle := 0.0
var rotation_progress := 0.0

func _ready():
	if connected_button:
		connected_button.connect("on_pressed", _on_button_pressed)
	else:
		printerr("No connected button attached to gate '", self.name, "'")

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
			rotation_happened = true
			
		rotation_progress += delta

func _on_button_pressed():
	if rotation_happened: return
	rotation_progress = 0.0
	
	var startoff_angle_deg = mesh.rotation_degrees.y
	var target_angle_deg = startoff_angle_deg + angle_addition
	
	startoff_angle = deg_to_rad(startoff_angle_deg)
	target_angle = deg_to_rad(target_angle_deg)
	
	rotating = true
