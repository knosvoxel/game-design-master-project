extends Area3D

@export var velocity_bonus := 5.0

func _on_body_entered(body):
	if body is Submarine:
		body.stream_addition = global_transform.basis * Vector3.LEFT * velocity_bonus

func _on_body_exited(body):
	if body is Submarine:
		body.stream_addition = Vector3.ZERO
