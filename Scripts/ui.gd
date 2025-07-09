extends Control

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")

@onready var interaction_box : Control = $Interactions
@onready var swap_lenses_hint : Label = $AvailableControls/GridContainer/SwapLenses/Label

@export var lens_sprites : Array[TextureRect]

@export var ui_border : Texture2D
@export var ui_border_filled : Texture2D

func _ready():
	for lens in lens_sprites:
		lens.visible = false
	
	interaction_box.visible = false
	swap_lenses_hint.visible = false
