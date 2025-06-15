extends Liftable

signal correct_rotation_hit

@onready var rotateable = $Rotateable

## if ture: object can't be lifted
@export var liftable_locked := false
## if true: object can't be rotated
@export var rotateable_locked := true

@export var expected_rotation := 90.0
var correct_rotation := false

@export var angle_addition := 90.0
@export var rotation_duration := 1.0

func _ready():
	super._ready()
	
	if rotateable_locked:
		rotateable.lock()
		rotateable.disable_collision()

	if liftable_locked:
		lock()
		disable_collision()
		
	rotateable.angle_addition = angle_addition
	rotateable.rotation_duration = rotation_duration
	

func _physics_process(delta):
	if fmod(floor(rad_to_deg(rotateable.mesh.rotation.y)), 360) == expected_rotation:
		correct_rotation = true
		emit_signal("correct_rotation_hit")
	else:
		correct_rotation = false

func placed_correctly():
	super.placed_correctly()
	rotateable.unlock()
	
