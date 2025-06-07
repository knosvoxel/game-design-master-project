extends Interactable
class_name InteractableButton

signal on_pressed

func interact():
	on_pressed.emit()
