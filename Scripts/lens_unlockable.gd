extends Interactable

@export var lens_to_unlock : Unlocks.LensType

func _ready():
	super._ready()
	
	if !lens_to_unlock:
		printerr("No selected lens type for Lens Unlockable '", self.name, "'")

func interact():
	Unlocks.unlock_lens(lens_to_unlock)
	
	queue_free()
