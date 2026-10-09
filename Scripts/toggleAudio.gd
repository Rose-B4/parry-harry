extends AudioStreamPlayer2D

@export var musicStartupTime : float = 3.0


func _ready() -> void:
	var storedVolume = volume_db
	volume_db = -80
	play()
	await get_tree().create_timer(musicStartupTime).timeout
	stop()
	play(0)
	volume_db = storedVolume
