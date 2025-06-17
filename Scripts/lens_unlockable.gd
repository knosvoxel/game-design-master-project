@tool
extends Interactable

@export var lens_to_unlock : Unlocks.LensType

@export var mat_red : ShaderMaterial
@export var mat_green : ShaderMaterial
@export var mat_blue : ShaderMaterial

func _ready():
	super._ready()
	match lens_to_unlock:
		Unlocks.LensType.RED: mesh.set_surface_override_material(0, mat_red)
		Unlocks.LensType.GREEN: mesh.set_surface_override_material(0, mat_green)
		Unlocks.LensType.BLUE: mesh.set_surface_override_material(0, mat_blue)

func interact():
	Unlocks.unlock_lens(lens_to_unlock)
	
	queue_free()
