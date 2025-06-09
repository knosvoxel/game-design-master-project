extends Node

enum LensType{
	RED,
	GREEN,
	BLUE
}

var submarine

func _ready():
	submarine = get_tree().root.get_child(1).get_node("Submarine/Submarine")
	print(submarine)

var unlocked_lenses : Array[LensType]

func unlock_lens(type : LensType) -> void:
	unlocked_lenses.push_back(type)
	
	submarine.unlock_lens(type)
