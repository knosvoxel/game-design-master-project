extends Examinable

@export_range(0, 4, 1) var id : int

@export var collection_audio : AudioStreamPlayer3D

func _ready():
	super._ready()

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_nodes_instance.visible = false
	
		Global.key_fragment_added(id)
		collection_audio.play()
	
		queue_free()
		submarine_camera.current = true
