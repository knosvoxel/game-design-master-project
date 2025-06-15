extends Interactable

@export var lens_to_unlock : Unlocks.LensType

func interact():
	Unlocks.unlock_lens(lens_to_unlock)
	
	queue_free()
