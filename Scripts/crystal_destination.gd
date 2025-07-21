@tool
extends LaserDestination

signal laser_hit_this_frame
signal laser_miss_this_frame

func _process(delta):
	if active_this_frame:
		emit_signal("laser_hit_this_frame")
	else:
		emit_signal("laser_miss_this_frame")
