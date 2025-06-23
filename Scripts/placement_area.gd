extends Node3D
class_name PlacementArea

@export var placement_position : Node3D
@export var area : Area3D

@export var apply_rotation := false
## only used if apply_rotation is true
@export var applied_rotation := Vector3.ZERO

@export var placeable_objects : Array[Liftable]
@export var valid_objects : Array[Liftable]

var placed_object : Liftable

func _ready():
	area.connect("body_entered", _on_body_entered)
	area.connect("body_exited", _on_body_exited)
	
	if placeable_objects.size() == 0:
		printerr("Placement Area '", self.name, "' doesn't accept any placeable objects")
	if valid_objects.size() == 0:
		printerr("Placement Area '", self.name, "' doesn't accept any valid objects")

func _process(delta):
	if placed_object:
		if placed_object.held_by_submarine == true:
			placed_object = null
		else:
			placed_object.linear_velocity = Vector3.ZERO
			placed_object.angular_velocity = Vector3.ZERO

func _on_body_entered(body):
	print(body)
	if body is Liftable and placeable_objects.has(body):
		body.in_placement_area = true
		body.hovered_placement_area = self
		if not body.held_by_submarine:
			place_object(body)
		
func _on_body_exited(body):
	if body is Liftable and placeable_objects.has(body):
		body.in_placement_area = false 
		body.hovered_placement_area = null

func place_object(body):
	placed_object = body
	body.global_position = placement_position.global_position
	if apply_rotation:
		body.rotation.x = deg_to_rad(applied_rotation.x)
		body.rotation.y = deg_to_rad(applied_rotation.y)
		body.rotation.z = deg_to_rad(applied_rotation.z)
	body.disable_collision()
	
	if valid_objects.has(body):
		body.valid_placement = true
		body.placed_correctly()
		body.lock()
