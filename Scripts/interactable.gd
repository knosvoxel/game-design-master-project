extends StaticBody3D
class_name Interactable

## Set this to interactable's own mesh, used for highlight outlines
@export var mesh : MeshInstance3D

## if "locked" is true object doesn't react to input
@export var locked := false

func _ready():
	if !mesh:
		printerr("No mesh attached to interactable '", self.name, "'")
	
	add_to_group("Interactable")

func interact():
	pass

func enable_collision():
	set_collision_mask_value(3, true)

func disable_collision():
	set_collision_mask_value(3, false)
	
func lock():
	locked = true

func unlock():
	locked = false
