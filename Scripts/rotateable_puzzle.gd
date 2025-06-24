extends Node3D

signal valid_state

@export var rotateables : Array[Rotateable]

func _process(delta):
	if rotateables.is_empty(): return
	
	var valid_state := true
	for rotateable in rotateables:
		if !rotateable.correct_state:
			valid_state = false
	
	if valid_state: emit_signal("valid_state")
		
	
