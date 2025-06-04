extends Node3D
class_name Interactable

# interactable's own mesh, used for highlights
@onready var mesh = $Mesh as MeshInstance3D

func interact():
	print("test")
