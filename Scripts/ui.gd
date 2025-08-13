extends Control

signal start_game
signal start_prologue

func _on_prologue_start():
	emit_signal("start_game")


func _on_start_menu_start_prologue():
	emit_signal("start_prologue")
