extends Node3D

@export var mesh : MeshInstance3D

@onready var lens_mat : ShaderMaterial = mesh.mesh.surface_get_material(0)

func enable_glow():
	lens_mat.set_shader_parameter("emissive_strength", 1.0)

func disable_glow():
	lens_mat.set_shader_parameter("emissive_strength", 0.0)
