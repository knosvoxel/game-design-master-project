extends Examinable

@export_range(0, 4, 1) var id : int

@export var collection_audio : AudioStreamPlayer3D

func _ready():
	super._ready()

func interact():
	super.interact()
	
	set_collision_layer_value(4, false)
	
	popup_nodes_instance.update_text(Global.collected_fragments)

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		collection_audio.play()
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_nodes_instance.visible = false
	
		Global.key_fragment_added(id)
	
		visible = false
		submarine_camera.current = true
