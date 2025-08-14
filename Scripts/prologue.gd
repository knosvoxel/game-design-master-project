extends Control

signal start

@export var intro_scenes : Array[PackedScene]

@export var cave_collapse_sound : AudioStreamPlayer2D

var current_scene = 1

func _ready():
	for scene in intro_scenes:
		var new_child = scene.instantiate()
		add_child(new_child)
		new_child.visible = false

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		_next_scene()
		
func start_prologue():
	visible = true
	current_scene = 1
	get_child(current_scene).visible = true
	
func _next_scene():
	if current_scene < intro_scenes.size():
		get_child(current_scene).visible = false
		current_scene += 1
		get_child(current_scene).visible = true
		if current_scene == intro_scenes.size():
			cave_collapse_sound.play()
			await wait(2)
			_start_game()
		
func _start_game():
	visible = false
	Global.ui_popup_visible = false
	
	emit_signal("start")

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
