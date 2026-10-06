extends Node

func _ready() -> void:
	($AnimationPlayer as AnimationPlayer).current_animation = "fadeIn"

func FinishAnim():
	queue_free()
