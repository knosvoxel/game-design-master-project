extends Control

@onready var label : Label = $MarginContainer/VBoxContainer/Label

func update_text(collected_fragments):
	match collected_fragments:
		0: label.text = "I found a strange piece of metal debris—it feels like it's part of something bigger."
		1: label.text = "This fragment fits perfectly with the first one."
		2: label.text = "The part is covered in salt, as if it had been lying here forever. I'm getting closer to the truth."
		3: label.text = "Another piece—and there are strange engravings on it."
		4: label.text = "The last fragment... I feel a slight vibration. Now I can finally find out what these pieces open."
