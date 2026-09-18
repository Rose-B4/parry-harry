extends Node
class_name BeatTracker


@export var bpm : float = 120

@export var allowedOffset : float = 0.25

signal quarterBeat
signal eighthBeat
signal buttonPressed(offset: float)

var lastOffset : float = 0
var currentBeat : int = 1
var currentOffset : float = 0

func _process(delta: float) -> void:
	# get the current position of the music
	currentOffset = getCurrentBeatPosition()
	
	# check if a quarter note just happend
	if(currentOffset < lastOffset):
		quarterBeat.emit()
		currentBeat += 1
		print(currentBeat)
	# check if an eighth note just happened
	elif(lastOffset < 0.5 && currentOffset > 0.5):
		eighthBeat.emit()
		
	if(Input.is_action_just_pressed("ui_accept")):
		buttonPressed.emit(currentOffset)
		
	# store the offset this frame to be referenced next frame
	lastOffset = currentOffset


# returns the percentage through the beat between 0 and 1
# ex) 0 = on the quarter beat, 0.5 = on the 8th beat 
func getCurrentBeatPosition() -> float:
	var currentPosition = $"..".get_playback_position()
	var offset = floatMod(currentPosition, 60.0/(bpm as float))
	var offsetAdjusted = offset  / (60.0 / bpm as float)
	return offsetAdjusted


# acts as the % operator but woks on floating point number
func floatMod(a : float, b : float) -> float:
	while(a > b):
		a -= b
	return a
