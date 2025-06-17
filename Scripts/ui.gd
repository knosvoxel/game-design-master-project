extends Control

@export var lens_sprites : Array[TextureRect]

func unlock_lens(type):
	lens_sprites[type].visible = true
	
