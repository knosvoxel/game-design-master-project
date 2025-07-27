extends Control

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")

@onready var interaction_box : Control = $Interactions
@onready var swap_lenses_hint : Label = $AvailableControls/GridContainer/SwapLenses/Label

@onready var key_fragments_ui : SubViewportContainer = $KeyFragments/GridContainer/MarginContainer2/KeyFragmentsUI
@onready var key_fragment_particle : GPUParticles2D = $KeyFragments/GridContainer/MarginContainer2/KeyFragmentsUI/GPUParticles2D

## key fragments
@onready var fragment_amount_label : Label = $KeyFragments/GridContainer/MarginContainer/Label

@export var fragment_texture : Texture2D
@export var key_texture : Texture2D

func _ready():
	interaction_box.visible = false
	swap_lenses_hint.visible = false
	
	fragment_amount_label.text = ""

func update_keyfragment_amount(amount):
	fragment_amount_label.text = str(amount) + "/5"

func enable_key_fragment(id):
	key_fragments_ui.enable_key_fragment(id)
	key_fragment_particle.emitting = true

func complete_key():
	fragment_amount_label.text = ""


func _on_start_menu_start():
	visible = true
	
	submarine.camera.current = true
