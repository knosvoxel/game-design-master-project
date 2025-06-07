extends Interactable
class_name Liftable

var held_by_submarine := false
var in_placement_area := false
var hovered_placement_area : PlacementArea

var valid_placement := false

var disabled := false

func lifted():
	self.sleeping = true
	held_by_submarine = true
	valid_placement = false

func let_go():
	self.sleeping = false
	held_by_submarine = false
	
	if in_placement_area:
		hovered_placement_area.place_object(self)

func placed_correctly():
	set_collision_layer_value(4, false)
	lock()
