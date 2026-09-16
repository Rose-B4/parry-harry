extends Node


@export var bpm : int = 120

@export var allowedOffset : float = 0.25

@export var leftPos : int = 150
@export var rightPos : int = 1000

signal quarterBeat
signal eighthBeat

var lastOffset : float = 0
var currentOffset : float = 0

func _process(delta: float) -> void:
	# get the current position of the music
	currentOffset = getCurrentBeatPosition()
	
	# check if a quarter note just happend
	if(currentOffset < lastOffset):
		quarterBeat.emit()
	# check if an eighth note just happened
	elif(lastOffset < 0.5 && currentOffset > 0.5):
		eighthBeat.emit()
		
	print(currentOffset)
	$"../../Placeholder".position.x = ((rightPos - leftPos) * currentOffset) + leftPos
	
	if(currentOffset > 0.5 - allowedOffset && currentOffset < 0.5 + allowedOffset):
		$"../../Placeholder2".modulate = Color.GREEN
	else:
		$"../../Placeholder2".modulate = Color.RED
		
	lastOffset = currentOffset


# returns the percentage through the beat between 0 and 1
# ex) 0 = on the quarter beat, 0.5 = on the 8th beat 
func getCurrentBeatPosition() -> float:
	var currentPosition = $"..".get_playback_position()
	var offset = floatMod(currentPosition, 1.0/(bpm as float / 60.0))
	var offsetAdjusted = offset  / (60.0 / bpm as float)
	return offsetAdjusted


# acts as the % operator but woks on floating point number
func floatMod(a : float, b : float) -> float:
	while(a > b):
		a -= b
	return a
