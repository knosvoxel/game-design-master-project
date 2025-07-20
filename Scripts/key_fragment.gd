extends Examinable

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_nodes_instance.visible = false
	
		Global.key_fragment_added()
	
		queue_free()
		submarine_camera.current = true
