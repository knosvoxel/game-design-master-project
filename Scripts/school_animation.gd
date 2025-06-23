extends PathFollow3D

@export var duration_per_loop := 60.0
@export var start_progression_offset := 0.5

var current_time := 0.0

func _ready():
	current_time = start_progression_offset * duration_per_loop
	progress_ratio = current_time

func _process(delta):
	current_time = fmod(current_time, duration_per_loop)
	
	progress_ratio = current_time / duration_per_loop

	current_time += delta
