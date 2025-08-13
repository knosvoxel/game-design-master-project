extends Control

signal start_prologue

@onready var prologue = $"../Prologue"

func _ready():
	Global.ui_popup_visible = true

func _on_quit_button_pressed():
	get_tree().quit()


func _on_start_button_pressed():
	visible = false
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	prologue.start_prologue()
	
	emit_signal("start_prologue")
