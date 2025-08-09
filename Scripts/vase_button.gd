extends InteractableButton

@export var animation_duration := 8.4

func interact():
	super.interact()
	
	var tween := create_tween()
	tween.tween_property(self, "position:y", 5.0, animation_duration)
	tween.tween_property(self, "rotation:y", TAU, animation_duration)
	
	set_collision_layer_value(4, false)
	
