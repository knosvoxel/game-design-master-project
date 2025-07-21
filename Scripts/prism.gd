@tool
extends LaserDestination
class_name Prism

@export var red_ray : Laser
@export var green_ray : Laser
@export var blue_ray : Laser

func _process(delta):
	_disable_rays()
	
	if active_this_frame:
		_cast_rays()
		

func _disable_rays():
	red_ray.disabled = true
	green_ray.disabled = true
	blue_ray.disabled = true
	
func _cast_rays():
	red_ray.disabled = false
	green_ray.disabled = false
	blue_ray.disabled = false
