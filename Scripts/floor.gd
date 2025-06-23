extends MeshInstance3D

var material : ShaderMaterial

var noise_texture : NoiseTexture2D
var noise : FastNoiseLite
var heightmap_image : Image

@onready var collider : CollisionShape3D = $StaticBody3D/CollisionShape3D
var shape : HeightMapShape3D

@export var min = 0.0
@export var max = 3.225

var width = 512
var height = 512

func _ready():
	material = get_surface_override_material(0)
	
	noise_texture = material.get_shader_parameter("height_noise")
	noise = noise_texture.noise
	
	heightmap_image = Image.create(width, height, false, Image.FORMAT_RF)
	
	for y in height:
		for x in width:
			var u = float(x) / float(width)
			var v = float(y) / float(height)
			var value = noise.get_noise_2d(u, v)
			var remapped = (value + 1.0) * 0.5
			heightmap_image.set_pixel(x, height - 1 - y, Color(remapped, 0, 0))
	
	#heightmap_image.convert(Image.FORMAT_RF)
	
	shape = collider.shape
	shape.update_map_data_from_image(heightmap_image, min, max)

#func _process(delta):
	#for y in height:
		#for x in width:
			#var u = float(x) / float(width)
			#var v = float(y) / float(height)
			#var value = noise.get_noise_2d(u, v)
			#heightmap_image.set_pixel(x, y, Color(value, 0, 0))
#
	#shape.update_map_data_from_image(heightmap_image, min, max)
