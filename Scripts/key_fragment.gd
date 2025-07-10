extends Interactable

func _ready():
	pass

func interact():
	Global.key_fragment_added()
	
	queue_free()
