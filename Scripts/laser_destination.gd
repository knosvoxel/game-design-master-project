extends StaticBody3D
class_name LaserDestination

@onready var mesh : MeshInstance3D = $Mesh

var material : StandardMaterial3D

var active_this_frame := false

func _ready():
	material = mesh.get_active_material(0)

func _process(delta):
	if active_this_frame:
		material.albedo_color = Color.RED
	else:
		material.albedo_color = Color.WHITE

	
	
