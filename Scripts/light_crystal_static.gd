extends Examinable

@export var light_crystal : RigidBody3D

func _ready():
	super._ready()

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_nodes_instance.visible = false
	
		queue_free()
		light_crystal.visible = true
		light_crystal.set_collision_layer_value(4, true)
		
		submarine_camera.current = true
