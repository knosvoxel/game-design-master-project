extends Liftable
class_name LightCrystal

@export var light_laser : Laser
@export var crystal_ghost : Node3D

var placed_in_area := false

func _ready():
	super._ready()

	light_laser.visible = false
	light_laser.disabled = true
	
func placed_correctly():
	super.placed_correctly()
	
	placed_in_area = true
	light_laser.visible = true
	light_laser.disabled = false
	crystal_ghost.visible = false
	
#func enable_laser():
	#light_laser.visible = true
	#light_laser.disabled = false
#
#func disable_laser():
	#light_laser.visible = false
	#light_laser.disabled = true
