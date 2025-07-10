extends Control

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")

@onready var interaction_box : Control = $Interactions
@onready var swap_lenses_hint : Label = $AvailableControls/GridContainer/SwapLenses/Label

## key fragments
@onready var fragment_amount_label : Label = $KeyFragments/GridContainer/MarginContainer/Label

@export var ui_border : Texture2D
@export var ui_border_filled : Texture2D

func _ready():
	interaction_box.visible = false
	swap_lenses_hint.visible = false
	
	fragment_amount_label.text = "0/5"

func update_keyfragment_amount(amount):
	fragment_amount_label.text = str(amount) + "/5"
