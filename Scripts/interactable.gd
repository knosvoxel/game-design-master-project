extends Node3D
class_name Interactable

# interactable's own mesh, used for highlights
@onready var mesh = $Mesh as MeshInstance3D
var mat : Material

func _ready():
	#var interactable_mat : Material = mesh.get_active_material(0)
	mat = mesh.get_active_material(0)

func interact():
	print("test")
