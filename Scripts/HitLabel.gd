extends Node

var timeAlive : float = 0.5

func _ready() -> void:
	$AnimationPlayer.current_animation = "label_bounce"
	await get_tree().create_timer(timeAlive).timeout
	queue_free()
