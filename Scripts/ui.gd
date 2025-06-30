extends Control

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")

@export var lens_sprites : Array[TextureRect]

@export var ui_border : Texture2D
@export var ui_border_filled : Texture2D

var current_light_state := 0

@export var lens_selection_boxes : Array[TextureRect]
var current_lens_tex_rect : TextureRect

func _ready():
	for lens in lens_sprites:
		lens.visible = false
		
	submarine.connect("light_state_changed", _update_light_state)
	
	current_lens_tex_rect = lens_selection_boxes[0]

func unlock_lens(type):
	lens_sprites[type].visible = true
	
func _update_light_state(new_state):
	if new_state == 0:
		current_lens_tex_rect.texture = ui_border
	else:
		current_lens_tex_rect.texture = ui_border
		lens_selection_boxes[new_state - 1].texture = ui_border_filled

	current_lens_tex_rect = lens_selection_boxes[new_state - 1]
