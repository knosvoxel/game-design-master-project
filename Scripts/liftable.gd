extends RigidBody3D
class_name Liftable

## Set this to interactable's own mesh, used for highlight outlines
@export var mesh : MeshInstance3D

## if "locked" is true object doesn't react to input
@export var locked := false

var held_by_submarine := false
var in_placement_area := false
var hovered_placement_area : PlacementArea

var valid_placement := false

# used when held
var expected_position := Vector3.ZERO

@export var start_frozen := false
var initial_lift := false

func _ready():
	if start_frozen:
		self.freeze = true
	if !mesh:
		printerr("No mesh attached to interactable '", self.name, "'")
		
	add_to_group("Interactable")

func enable_collision():
	set_collision_mask_value(3, true)

func disable_collision():
	set_collision_mask_value(3, false)
	
func lock():
	locked = true

func unlock():
	locked = false

func _integrate_forces(state):
	if held_by_submarine:
		var new_transform = state.transform
		new_transform.origin = expected_position
		state.transform = new_transform

func lifted():
	if start_frozen && !initial_lift:
		self.freeze = false
		initial_lift = true
	set_collision_mask_value(1, false)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	held_by_submarine = true
	valid_placement = false

func let_go():
	held_by_submarine = false
	set_collision_mask_value(1, true)
	
	if in_placement_area:
		hovered_placement_area.place_object(self)

func placed_correctly():
	set_collision_layer_value(4, false)
	self.freeze = true
	lock()
