@tool
extends Node3D
class_name CrystalHitsManager

signal open_door

var red_active := false
var green_active := false
var blue_active := false

func _process(delta):
	if red_active and green_active and blue_active:
		emit_signal("open_door")

func _on_crystal_destination_red_laser_hit_this_frame():
	red_active = true


func _on_crystal_destination_red_laser_miss_this_frame():
	red_active = false


func _on_crystal_destination_green_laser_hit_this_frame():
	green_active = true


func _on_crystal_destination_green_laser_miss_this_frame():
	green_active = false


func _on_crystal_destination_blue_laser_hit_this_frame():
	blue_active = true


func _on_crystal_destination_blue_laser_miss_this_frame():
	blue_active = false
