extends Liftable

@onready var rotateable = $Rotateable

## if ture: object can't be lifted
@export var liftable_locked := false
## if true: object can't be rotated
@export var rotateable_locked := true

@export var expected_rotation := 90.0
var correct_rotation := false

func _ready():
	if rotateable_locked:
		rotateable.lock()
		rotateable.disable_collision()

	if liftable_locked:
		lock()
		disable_collision()

func _process(delta):
	if fmod(floor(rad_to_deg(rotateable.mesh.rotation.y)), 360) == expected_rotation:
		correct_rotation = true
	else:
		correct_rotation = false

func placed_correctly():
	super.placed_correctly()
	rotateable.unlock()
	
