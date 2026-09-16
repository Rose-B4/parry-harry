extends Node2D

@export var leftPos : int = 150
@export var rightPos : int = 1000

var beatTracker : BeatTracker

func _ready() -> void:
	beatTracker = $"../AudioStreamPlayer2D/BeatTracker"
	
func _process(delta: float) -> void:
	var currentOffset = beatTracker.currentOffset
	if(currentOffset < 0.5):
		position.x = ((rightPos - leftPos) * (currentOffset + 0.5)) + leftPos
	else:
		position.x = ((rightPos - leftPos) * (currentOffset - 0.5)) + leftPos
