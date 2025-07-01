@tool
extends Interactable

@onready var unlock_popup = $UnlockPopup

@export var lens_to_unlock : Unlocks.LensType

@export var mat_red : ShaderMaterial
@export var mat_green : ShaderMaterial
@export var mat_blue : ShaderMaterial

@export var unlock_camera : Camera3D
var submarine_camera : Camera3D

var popup_visible := false
var interacted := false

func _ready():
	super._ready()
	
	match lens_to_unlock:
		Unlocks.LensType.RED: mesh.set_surface_override_material(0, mat_red)
		Unlocks.LensType.GREEN: mesh.set_surface_override_material(0, mat_green)
		Unlocks.LensType.BLUE: mesh.set_surface_override_material(0, mat_blue)

	if !unlock_camera:
		printerr("Select a camera to use for lens unlock ", self.name)
		
	submarine_camera = get_viewport().get_camera_3d()
	
	unlock_popup.visible = false

func _unhandled_input(event):
	if event.is_action_pressed("interact") && popup_visible:
		Global.lens_ui_popup_visible = false
		popup_visible = false
		
		unlock_popup.visible = false
		Unlocks.unlock_lens(lens_to_unlock)
		
	
		queue_free()
		submarine_camera.current = true

func interact():
	if !interacted:
		interacted = true
		unlock_camera.current = true
		
		_enable_unlock_popup()

func _enable_unlock_popup():
	unlock_popup.visible = true
	popup_visible = true
	Global.lens_ui_popup_visible = true
