extends Node2D



@export var leftPos : int = 150
@export var rightPos : int = 1000

func _button_pressed(offset: float) -> void:
	if(offset < 0.5):
		position.x = ((rightPos - leftPos) * (offset + 0.5)) + leftPos
	else:
		position.x = ((rightPos - leftPos) * (offset - 0.5)) + leftPos
