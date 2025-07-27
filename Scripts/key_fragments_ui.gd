extends SubViewportContainer

@export var key_fragments : Array[MeshInstance3D]

func _ready():
	$StencilViewport/AnimationPlayer.play("key_movement")
	
	for key_fragment in key_fragments:
		key_fragment.visible = false

func enable_key_fragment(id):
	key_fragments[id].visible = true
