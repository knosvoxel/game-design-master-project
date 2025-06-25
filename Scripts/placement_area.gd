extends Interactable
class_name PlacementArea

@export var placement_position : Marker3D

@export var apply_rotation := false
## only used if apply_rotation is true
@export var applied_rotation := Vector3.ZERO

@export var placeable_objects : Array[Liftable]
@export var valid_objects : Array[Liftable]

@export var lerp_speed = 1.0

var placed_object : Liftable

func _ready():
	super._ready()
	
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)
	
	print(placement_position)

func _process(delta):
	if placed_object:
		if placed_object.held_by_submarine:
			placed_object = null
		else:
			placed_object.linear_velocity = Vector3.ZERO
			placed_object.angular_velocity = Vector3.ZERO
			
			# Smoothly move position
			var current_pos = placed_object.global_transform.origin
			var target_pos = placement_position.global_position
			var new_pos = current_pos.lerp(target_pos, lerp_speed * delta)

			# Smoothly move rotation (if enabled)
			var current_basis = placed_object.global_transform.basis
			var target_basis : Basis
			if apply_rotation:
				target_basis = Basis.from_euler(Vector3(
					deg_to_rad(applied_rotation.x),
					deg_to_rad(applied_rotation.y),
					deg_to_rad(applied_rotation.z)
				))
			else:
				target_basis = placed_object.global_transform.basis

			var new_basis = current_basis.slerp(target_basis, lerp_speed * delta)

			# Apply new transform
			var new_transform = placed_object.global_transform
			new_transform.origin = new_pos
			new_transform.basis = new_basis
			placed_object.global_transform = new_transform

			# Check for snap threshold
			if current_pos.distance_to(target_pos) < 0.01:
				placed_object.freeze = true
				placed_object.linear_velocity = Vector3.ZERO
				placed_object.angular_velocity = Vector3.ZERO

				if valid_objects.has(placed_object):
					placed_object.disable_collision()
					placed_object.valid_placement = true
					placed_object.placed_correctly()
					placed_object.lock()

				placed_object = null
				
func _on_body_entered(body):
	if body is Liftable and placeable_objects.has(body):
		body.in_placement_area = true
		body.hovered_placement_area = self
		if not body.held_by_submarine:
			place_object(body)
		
func _on_body_exited(body):
	if body is Liftable and placeable_objects.has(body):
		body.in_placement_area = false 
		body.hovered_placement_area = null

func interact():
	pass

func place_object(liftable : Liftable):
	#liftable
	liftable.freeze = true

	#var new_transform = liftable.global_transform
	#new_transform.origin = placement_position.global_position
#
	#if apply_rotation:
		#new_transform.basis = Basis.from_euler(Vector3(
			#deg_to_rad(applied_rotation.x),
			#deg_to_rad(applied_rotation.y),
			#deg_to_rad(applied_rotation.z)
			#))
#
	#PhysicsServer3D.body_set_state(
		#liftable.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, new_transform
	#)
	
	placed_object = liftable
	
	#if valid_objects.has(liftable):
		#liftable.disable_collision()
		#
		#liftable.valid_placement = true
		#liftable.placed_correctly()
		#liftable.lock()
