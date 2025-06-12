extends Interactable
class_name Liftable

var held_by_submarine := false
var in_placement_area := false
var hovered_placement_area : PlacementArea

var valid_placement := false

@export var start_frozen := false

func _ready():
	self.freeze_mode = 0
	
	if start_frozen:
		self.freeze = true

func lifted():
	self.freeze = true
	held_by_submarine = true
	valid_placement = false

func let_go():
	self.freeze = false
	held_by_submarine = false
	
	if in_placement_area:
		hovered_placement_area.place_object(self)

func placed_correctly():
	set_collision_layer_value(4, false)
	self.freeze = true
	lock()
