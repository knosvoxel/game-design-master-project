extends Interactable
class_name Examinable

@onready var popup_parent = $PopupParent

@export var unlock_camera : Camera3D

@onready var submarine : Node3D = get_tree().get_first_node_in_group("Submarine")
var submarine_camera : Camera3D

@export var popup_nodes : PackedScene

var popup_visible := false
var interacted := false

func _ready():
	super._ready()

	if !unlock_camera:
		printerr("Select a camera to use for lens unlock ", self.name)
		
	submarine_camera = submarine.camera
	
	if popup_parent:
		popup_parent.visible = false
	if popup_nodes:
		popup_parent.add_child(popup_nodes.instantiate())

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_parent.visible = false
	
		queue_free()
		submarine_camera.current = true

func interact():
	if !interacted:
		interacted = true
		unlock_camera.current = true
		
		_enable_ui_popup()

func _enable_ui_popup():
	popup_parent.visible = true
	popup_visible = true
	Global.ui_popup_visible = true
