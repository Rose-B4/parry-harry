extends CanvasLayer

func _ready() -> void:
	visible = true
	($AnimationPlayer as AnimationPlayer).current_animation = "fadeIn"

func FinishAnim():
	queue_free()
