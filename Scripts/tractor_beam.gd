extends RayCast3D

@onready var beam_mesh = $BeamMesh

func _process(delta):
	var cast_point
	force_raycast_update()
	
	if is_colliding():
		cast_point = to_local(get_collision_point())
		
		beam_mesh.mesh.height = cast_point.y
		beam_mesh.position.y = cast_point.y / 2


func update_beam(liftable : Liftable):
	look_at(liftable.global_position)
	rotate_z(deg_to_rad(90))
