extends Control

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")

@onready var interaction_box : Control = $Interactions
@onready var swap_lenses_hint : Label = $AvailableControls/GridContainer/SwapLenses/Label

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
	submarine.connect("update_interaction_box", _update_interaction_box)
	
	interaction_box.visible = false
	swap_lenses_hint.visible = false
	current_lens_tex_rect = lens_selection_boxes[0]

func unlock_lens(type):
	lens_sprites[type].visible = true
	
	if type == Unlocks.LensType.RED:
		swap_lenses_hint.visible = true
	
func _update_light_state(new_state):
	if new_state == 0:
		current_lens_tex_rect.texture = ui_border
		swap_lenses_hint.text = "Enable lens"
	else:
		current_lens_tex_rect.texture = ui_border
		lens_selection_boxes[new_state - 1].texture = ui_border_filled
		swap_lenses_hint.text = "Disable lens"

	current_lens_tex_rect = lens_selection_boxes[new_state - 1]
		
func _update_interaction_box(visible :bool, text):
	if Global.lens_ui_popup_visible:
		interaction_box.visible = false
	else:
		interaction_box.visible = visible
	interaction_box.get_node("Interactions/Label").set_text(text)
	
