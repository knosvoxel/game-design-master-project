@tool
extends GPUParticles3D

@export var parent : Node3D
@export var gravity : Vector3

func _process(delta):
	var parent_transform = parent.global_transform
	var rotated_gravity = parent_transform.basis * gravity 
	
	process_material.gravity = rotated_gravity
