extends Node3D

@onready var beam_mesh = $BeamMesh

func update_beam(liftable : Liftable):
	look_at(liftable.global_position, Vector3.UP)
	#rotate_z(deg_to_rad(-90))
	var rot = Transform3D(Basis(Vector3(1, 0, 0), deg_to_rad(90)), Vector3.ZERO)
	global_transform *= rot

	var hit_pos = to_local(liftable.global_position)
	
	beam_mesh.mesh.height = hit_pos.y
	beam_mesh.position.y = hit_pos.y / 2
