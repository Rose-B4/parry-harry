extends AudioStreamPlayer2D

@export var musicStartupTime : float = 3.0

func _ready() -> void:
	await get_tree().create_timer(musicStartupTime).timeout
	play()
