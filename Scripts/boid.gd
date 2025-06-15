extends Node3D
class_name Boid

# TODO: Move to custom resource
@export var ALIGNMENT_WEIGHT := 0.4
@export var COHESION_WEIGHT := 0.2
@export var SEPARATION_WEIGHT := 0.2
@export var COLLIDER_IMPACT_WEIGHT := 0.2
@export var NEIGHBOUR_RADIUS := 3.0

@export var MAX_SPEED := 3.0
@export var MIN_SPEED := 1.0

@export var MAX_ACCELERATION := 0.2
@export var ROTATION_SPEED := 2.0

var alignment := Vector3.ZERO
var cohesion := Vector3.ZERO
var separation := Vector3.ZERO
var collider_impact := Vector3.ZERO
var count := 0

var unit_array : Array[Boid] = []
var overlapping_colliders : Array[CollisionObject3D] = []
var velocity := Vector3.ZERO

func _ready():
	randomize()
	
func _physics_process(delta):
	alignment = Vector3.ZERO
	cohesion = Vector3.ZERO
	separation = Vector3.ZERO
	collider_impact = Vector3.ZERO
	count = 0
	
	for unit : Boid in unit_array:
		var dist = global_position.distance_to(unit.global_position)
		if unit != self and dist < NEIGHBOUR_RADIUS:
			alignment += unit.velocity
			cohesion += unit.global_position
			separation += (global_position - unit.global_position) / dist
			count += 1
		
	if count > 0:
		calc_alignment()
		calc_cohesion()
		calc_separation()
		calc_collider_impact()
		
	velocity += alignment * ALIGNMENT_WEIGHT + cohesion * COHESION_WEIGHT + separation * SEPARATION_WEIGHT + collider_impact * COLLIDER_IMPACT_WEIGHT
	if velocity.length() > MAX_SPEED:
		velocity = velocity.normalized() * randf_range(MIN_SPEED, MAX_SPEED)
	elif velocity.length() == 0:
		velocity = Vector3(randf(), randf(), randf())
		velocity = velocity.normalized() * MAX_SPEED

	var direction = velocity.normalized()
	var current_rotation = get_rotation()
	if direction != Vector3.ZERO : 
		var target_basis = Basis.looking_at(-direction, Vector3.UP)
		var current_basis = transform.basis
		var t = ROTATION_SPEED * delta
		var new_basis = current_basis.orthonormalized().slerp(target_basis, t)
		transform.basis = new_basis
	
	global_position += velocity * delta

func calc_alignment():
	alignment = alignment / count
	alignment = alignment.normalized() * MAX_SPEED - velocity
	if alignment.length() > MAX_ACCELERATION:
		alignment = alignment.normalized() * MAX_ACCELERATION
		
func calc_cohesion():
	cohesion = (cohesion / count) - global_position
	cohesion = cohesion.normalized() * MAX_SPEED - velocity
	if cohesion.length() > MAX_ACCELERATION:
		cohesion = cohesion.normalized() * MAX_ACCELERATION
		
func calc_separation():
	separation = separation / count
	if separation.length() > 0:
		separation = separation.normalized() * MAX_SPEED - velocity
		if separation.length() > MAX_ACCELERATION:
			separation = separation.normalized() * MAX_ACCELERATION

func calc_collider_impact():
	var direction = Vector3.ZERO
	if overlapping_colliders.size() > 0:
		for collider : CollisionObject3D in overlapping_colliders:
			var diff = collider.global_position - global_position
			direction -= diff.normalized() / diff.length_squared()
	return direction.normalized()

func _on_area_3d_area_entered(area : Area3D):
	if area.get_collision_layer_value(7):
		unit_array.append(area.get_parent())


func _on_area_3d_area_exited(area):
	if area.get_collision_layer_value(7):
		unit_array.erase(area.get_parent())


func _on_area_3d_body_entered(body : CollisionObject3D):
	print(body.name)
	if body.get_collision_mask_value(1) or body.get_collision_mask_value(3):
		overlapping_colliders.append(body)


func _on_area_3d_body_exited(body : CollisionObject3D):
	if body.get_collision_mask_value(1) or body.get_collision_mask_value(3):
		overlapping_colliders.erase(body)
