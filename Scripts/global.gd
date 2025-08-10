extends Node

@onready var ui : Control = get_tree().get_first_node_in_group("UI")

var key_fragments_to_collect := 5
var collected_fragments := 0

var ui_popup_visible := false

var key_completed := false

func key_fragment_added(id):
	collected_fragments += 1
	
	ui.update_keyfragment_amount(collected_fragments)
	ui.enable_key_fragment(id)
	
	if collected_fragments >= key_fragments_to_collect:
		complete_key()
	
func complete_key():
	key_completed = true
	
	ui.complete_key()

func key_used():
	ui.remove_key()
