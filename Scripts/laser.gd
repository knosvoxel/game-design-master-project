@tool
extends Node3D
class_name Laser

# Raycast Direction in -Z direction
@export var raycast_length := 10.0
@export var max_bounces = 10

@export var only_collide_with_interactable := false
@export var disabled := false

@export var ray_material : Material
@export var no_hit_material : Material

@export var laser_width := 0.025

@export var laser_destinations : Array[LaserDestination]

@export_flags_2d_render var visual_layer := 4
@export_flags_3d_physics var collision_mask := 1

var hit_wrong_object := false

func _ready():
	if !ray_material:
		printerr("Laser '", self.name, "' has no attached ray_material")
	if !laser_destinations:
		printerr("Laser '", self.name, "' has no valid target destinations")

func _physics_process(delta):
	if disabled: return
	
	hit_wrong_object = false
	
	var space_state = get_world_3d().direct_space_state
	
	var dir = global_basis * Vector3.FORWARD
	var from = global_position
	var to = global_position + dir * raycast_length
	var result : Dictionary

	var rays_to_shoot = 1 + max_bounces
	for i in range(rays_to_shoot):
		var query = PhysicsRayQueryParameters3D.create(from, to, collision_mask)
		
		result = space_state.intersect_ray(query)
		
		for laser_destination in laser_destinations:
			laser_destination.active_this_frame = false
		
		if result.size() == 0:
			# Bouce hits nothing
			line(from, to, no_hit_material, 0.025)
			break
		
		var result_collider : CollisionObject3D = result["collider"]
		if result_collider is LaserDestination && laser_destinations.has(result_collider):
			# laser hits destination
			line(from, result["position"], ray_material, 0.025)
			
			result_collider.active_this_frame = true
			break
		else:
			#laser bounces
			if !result["collider"].is_in_group("Interactable") and only_collide_with_interactable:
				hit_wrong_object = true
			
			if not hit_wrong_object:
				line(from, result["position"], ray_material, 0.025)
			else:
				line(from, result["position"], no_hit_material, 0.025)
				break
			
			var epsilon = 0.01
			dir = dir.bounce(result["normal"])
			from = result["position"] + result["normal"].normalized() * epsilon
			to = from + dir * raycast_length

func line(pos1 : Vector3, pos2 : Vector3, material : Material, persist_ms = 0):
	var mesh_instance := MeshInstance3D.new()
	var cylinder_mesh := CylinderMesh.new()

	var distance := pos1.distance_to(pos2)
	cylinder_mesh.top_radius = laser_width
	cylinder_mesh.bottom_radius = laser_width
	cylinder_mesh.height = distance
	cylinder_mesh.radial_segments = 4
	
	
	mesh_instance.mesh = cylinder_mesh
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh_instance.material_override = material
	mesh_instance.layers = visual_layer
	
	var mid_point := (pos1 + pos2) * 0.5
	
	var up := Vector3.UP
	var direction := pos2 - pos1
	if direction.normalized().dot(up) > 0.999:
		up = Vector3.FORWARD
	
	var basis := Basis()
	basis = basis.looking_at(direction.normalized(), up)
	basis = basis.rotated(basis.x, deg_to_rad(90))
	
	var transform := Transform3D(basis, mid_point)
	mesh_instance.transform = transform

	get_tree().root.add_child(mesh_instance)

	
	return await final_cleanup(mesh_instance, persist_ms)

func final_cleanup(mesh_instance : MeshInstance3D, persist_ms : float):
	if persist_ms == 1:
		await get_tree().physics_frame
		mesh_instance.queue_free()
	elif persist_ms > 0:
		await  get_tree().create_timer(persist_ms).timeout
		mesh_instance.queue_free()
	else:
		return mesh_instance
