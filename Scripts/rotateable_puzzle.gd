extends Node3D

signal valid_state

@export var rotateables : Array[CollisionObject3D]

func _process(delta):
	if rotateables.is_empty(): return
	
	var valid_state := true
	for rotateable in rotateables:
		if !rotateable.correct_rotation:
			valid_state = false
	
	if valid_state: emit_signal("valid_state")
		
	
