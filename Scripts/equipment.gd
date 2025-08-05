extends Examinable

@onready var collection_audio : AudioStreamPlayer3D = $AudioStreamPlayer3D

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		submarine.enable_equipment()
		collection_audio.play()
		
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_nodes_instance.visible = false
	
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
		submarine_camera.current = true
	
