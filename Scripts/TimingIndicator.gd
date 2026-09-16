extends Sprite2D

var beatTracker : BeatTracker

func _ready() -> void:
	beatTracker = $"../AudioStreamPlayer2D/BeatTracker"

func _process(delta: float) -> void:
	var currentOffset = beatTracker.currentOffset
	var allowedOffset = beatTracker.allowedOffset
	if(currentOffset < allowedOffset || currentOffset > 1 - allowedOffset):
		modulate = Color.GREEN
	else:
		modulate = Color.RED
