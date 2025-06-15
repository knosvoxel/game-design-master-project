extends Node3D
class_name BoidManager

var boid_scene = preload("res://Scenes/boid.tscn")
@export var num_of_boids : int = 20
@export var spawn_radius := 5.0

func _ready():
	randomize()
	for i in num_of_boids:
		var pos = position + Vector3(randf(), randf(), randf()).normalized() * spawn_radius
		spawn_unit(pos)


func spawn_unit(new_position):
	var boid = boid_scene.instantiate()
	boid.position = new_position
	add_child(boid)
