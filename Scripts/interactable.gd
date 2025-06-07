extends CollisionObject3D
class_name Interactable

# interactable's own mesh, used for highlights
@export var mesh : MeshInstance3D

## if "locked" is true object doesn't react to input
@export var locked := false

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
