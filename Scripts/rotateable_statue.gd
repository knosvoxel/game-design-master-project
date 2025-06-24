extends Liftable

@onready var rotateable : Rotateable = $Rotateable

## vase arrow
@export var arrow_mesh : MeshInstance3D 
@onready var arrow_mesh_mat : ShaderMaterial
## pillar arrow
@export var associated_arrow : MeshInstance3D
@export var correct_state_mat : ShaderMaterial

## if ture: object can't be lifted
@export var liftable_locked := false
## if true: object can't be rotated
@export var rotateable_locked := true

@export var rotation_state_amount := 4
## duration in seconds
@export var rotation_duration := 1.0
@export var startoff_rotation_state := 0
@export var expected_rotation_state := 0

func _ready():
	super._ready()
	
	if associated_arrow:
		#printerr("No associated_arrow attached for node ", self.name)
		arrow_mesh_mat = arrow_mesh.mesh.surface_get_material(0)
		
		arrow_mesh = arrow_mesh.duplicate()
		associated_arrow = associated_arrow.duplicate()
	
	rotateable.reapply_settings(rotation_state_amount, rotation_duration, startoff_rotation_state, expected_rotation_state)
	
	if rotateable_locked:
		rotateable.lock()
		rotateable.disable_collision()
		rotateable.set_collision_layer_value(4, false)

	if liftable_locked:
		lock()
		disable_collision()
		set_collision_layer_value(4, false)

func _process(delta):
	if name == "Rotateable Statue3":
		print(rotateable.correct_state)
		print(arrow_mesh.get_surface_override_material(0))
		print(associated_arrow.get_surface_override_material(0))
	
	if arrow_mesh && associated_arrow:
		if rotateable.correct_state:
			arrow_mesh.set_surface_override_material(0, correct_state_mat)
			associated_arrow.set_surface_override_material(0, correct_state_mat)
		else:
			arrow_mesh.set_surface_override_material(0, arrow_mesh_mat)
			associated_arrow.set_surface_override_material(0, arrow_mesh_mat)

	
func lifted():
	super.lifted()

func placed_correctly():
	super.placed_correctly()
	rotateable.unlock()
	rotateable.set_collision_layer_value(4, true)
