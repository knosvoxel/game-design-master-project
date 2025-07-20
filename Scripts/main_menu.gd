extends Control

signal Start

func _ready():
	Global.ui_popup_visible = true

func _on_quit_button_pressed():
	get_tree().quit()


func _on_start_button_pressed():
	visible = false
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	Global.ui_popup_visible = false
	
	emit_signal("Start")
