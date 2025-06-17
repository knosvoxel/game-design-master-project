extends Node3D

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")
@onready var control : Control = $SubViewport/Control

@export var max_dist := 25.0
@export var min_dist := 5.0

func _process(delta):
		var dist_to_submarine = (global_position - submarine.global_position).length()
		var dist_clamped = clamp(dist_to_submarine, min_dist, max_dist)
		var dist_normalized = 1.0 - (dist_clamped / max_dist)
		
		control.modulate.a = dist_normalized
