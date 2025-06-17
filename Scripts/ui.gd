extends Control

@export var lens_sprites : Array[TextureRect]

func _ready():
	for lens in lens_sprites:
		lens.visible = false

func unlock_lens(type):
	lens_sprites[type].visible = true
	
