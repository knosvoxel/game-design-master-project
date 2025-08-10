extends Area3D

@export var end_ui : PackedScene

var ui : Control
var progress := 0.0

var duration := 2.0

var enable := false

func _ready():
	ui = end_ui.instantiate()
	add_child(ui)
	
	ui.modulate = Color(1.0, 1.0, 1.0, 0.0)

func _process(delta):
	if enable && progress <= duration:
		
		var current = progress / duration
		
		ui.modulate = Color(1.0, 1.0, 1.0, current)
		
		progress += delta

func _on_body_entered(body):
	if body is Submarine:
		Global.ui_popup_visible = true
		enable = true
