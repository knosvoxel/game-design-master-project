extends Node

enum LensType{
	RED,
	GREEN,
	BLUE
}

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")
@onready var ui : Control = get_tree().get_first_node_in_group("UI")

var unlocked_lenses : Array[LensType]

var lens_ui_popup_visible := false

func unlock_lens(type : LensType) -> void:
	unlocked_lenses.push_back(type)
	
	submarine.unlock_lens(type)
	ui.unlock_lens(type)
