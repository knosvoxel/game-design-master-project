@tool
extends Interactable

@onready var popup_parent = $PopupParent

@export var lens_to_unlock : Global.LensType

@export var mat_red : ShaderMaterial
@export var mat_green : ShaderMaterial
@export var mat_blue : ShaderMaterial

@export var unlock_camera : Camera3D
var submarine_camera : Camera3D

@export var popup_nodes : PackedScene

var popup_visible := false
var interacted := false

func _ready():
	super._ready()
	
	match lens_to_unlock:
		Global.LensType.RED: mesh.set_surface_override_material(0, mat_red)
		Global.LensType.GREEN: mesh.set_surface_override_material(0, mat_green)
		Global.LensType.BLUE: mesh.set_surface_override_material(0, mat_blue)

	if !unlock_camera:
		printerr("Select a camera to use for lens unlock ", self.name)
		
	submarine_camera = get_viewport().get_camera_3d()
	
	popup_parent.visible = false
	if popup_nodes:
		popup_parent.add_child(popup_nodes.instantiate())

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.lens_ui_popup_visible = false
		popup_visible = false
		
		popup_parent.visible = false
		Global.unlock_lens(lens_to_unlock)
		
	
		queue_free()
		submarine_camera.current = true

func interact():
	if !interacted:
		interacted = true
		unlock_camera.current = true
		
		_enable_unlock_popup()

func _enable_unlock_popup():
	popup_parent.visible = true
	popup_visible = true
	Global.lens_ui_popup_visible = true
