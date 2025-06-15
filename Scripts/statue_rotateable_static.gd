extends Rotateable
class_name statue_rotateable

signal correct_rotation_hit

@export var expected_rotation := 90.0

var correct_rotation := false

func _physics_process(delta):
	if fmod(floor(rad_to_deg(mesh.rotation.y)), 360) == expected_rotation:
		correct_rotation = true
		emit_signal("correct_rotation_hit")
	else:
		correct_rotation = false
