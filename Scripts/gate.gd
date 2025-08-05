extends Node3D

@onready var mesh = $fence_gate
@onready var gate_opening_sound : AudioStreamPlayer3D = $fence_gate/GateOpeningSound

@onready var particles : GPUParticles3D = $fence_gate/GPUParticles3D

## node that emits a signal to activate the gate
@export var activator : Node3D
## look for activator's emitted signal name at activator: Node -> Signals
@export var activator_signal_name : String

## rotation in degrees
@export var angle_addition := 90.0
## duration in seconds
@export_range(0.0, 8.4) var rotation_duration := 1.0

var rotation_happened := false
var rotating := false

var current_angle := 0.0
var startoff_angle := 0.0
var target_angle := 0.0
var rotation_progress := 0.0

func _ready():
	if activator:
		activator.connect(activator_signal_name, _on_activation)
	else:
		printerr("No connected activator attached to gate '", self.name, "'")

func _process(delta):
	if rotating:
		var current_progress = rotation_progress / rotation_duration
		current_angle = lerp(startoff_angle, target_angle, current_progress)
		
		mesh.rotation.y = current_angle
		
		# last step
		if target_angle >= 0.0 && current_angle >= target_angle or \
			target_angle <= 0.0 && current_angle <= target_angle:
			mesh.rotation.y = target_angle
			current_angle = target_angle
			rotating = false
			rotation_happened = true
			
			particles.emitting = false
			
		rotation_progress += delta

func _on_activation():
	if rotation_happened: return
	
	particles.emitting = true
	
	rotation_happened = true
	rotation_progress = 0.0
	
	var startoff_angle_deg = mesh.rotation_degrees.y
	var target_angle_deg = startoff_angle_deg + angle_addition
	
	startoff_angle = deg_to_rad(startoff_angle_deg)
	target_angle = deg_to_rad(target_angle_deg)
	
	gate_opening_sound.play()
	var tween := create_tween()
	tween.tween_property(gate_opening_sound, "volume_db", -10.0, rotation_duration)
	
	rotating = true
