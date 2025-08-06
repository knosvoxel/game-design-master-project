extends Examinable
class_name  Collectable

@export var particles : GPUParticles3D

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.ui_popup_visible = false
		popup_visible = false
		
		popup_nodes_instance.visible = false
		
		particles.emitting = false
	
		submarine_camera.current = true
		
		set_collision_layer_value(4, false)
