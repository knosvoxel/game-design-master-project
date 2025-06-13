extends MultiMeshInstance3D

@export var capsule_radius := 1.0
@export var capsule_height := 1.0

@export var radius_distribution_curve : Curve
#@export var radius_bias := 2.0

func _ready():
	for i in range(multimesh.instance_count):
		var pos = Transform3D()
		
		var angle = randf() * TAU
		var radius_factor = radius_distribution_curve.sample(randf())
		var radius = radius_factor * capsule_radius # sqrt for even distribution
		var x = cos(angle) * radius
		var z = sin(angle) * radius
		var y = randf() * capsule_height - capsule_height / 2.0
		
		pos = pos.translated(Vector3(x, y, z))
		multimesh.set_instance_transform(i, pos)
		multimesh.set_instance_custom_data(i, Color(randf(), randf(), randf()))
