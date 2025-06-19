@tool
extends Node3D

@onready var mesh: MeshInstance3D = $"vase combined"

@export var detail_color_1: Color:
	set(new_color):
		detail_color_1 = new_color
		_update_colors()

@export var detail_color_2: Color:
	set(new_color):
		detail_color_2 = new_color
		_update_colors()

var texture_mat: ShaderMaterial
var ring_noise: NoiseTexture2D
var noise_color_ramp: Gradient

func _ready():
	if mesh:
		var mat: ShaderMaterial = mesh.get_surface_override_material(0)
		texture_mat = mat.duplicate()
		mesh.set_surface_override_material(0, texture_mat)

		# Duplicate the NoiseTexture2D resource
		ring_noise = texture_mat.get_shader_parameter("ring_noise_2").duplicate()
		texture_mat.set_shader_parameter("ring_noise_2", ring_noise)

		# Duplicate the Gradient inside the NoiseTexture2D
		noise_color_ramp = ring_noise.color_ramp.duplicate()
		ring_noise.color_ramp = noise_color_ramp

		_update_colors()

func _update_colors():
	if noise_color_ramp:
		noise_color_ramp.set_color(0, detail_color_1)
		noise_color_ramp.set_color(1, detail_color_2)
