extends Interactable
class_name Liftable

@export var liftable := true

func interact():
	print("lift")

func lifted():
	self.freeze = true

func let_go():
	self.freeze = false
