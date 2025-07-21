@tool
extends StaticBody3D
class_name LaserDestination

@export var mesh : MeshInstance3D

signal valid_state

var material : Material

var active_this_frame := false


func _ready():
	material = mesh.get_active_material(0)

func _process(delta):
	if active_this_frame:
		material.albedo_color = Color.RED
	else:
		material.albedo_color = Color.WHITE
		
	if active_this_frame: emit_signal("valid_state")

	
	
