extends Node
class_name BeatTracker


@export var bpm : float = 120

@export var allowedOffset : float = 0.5

@export var callibratedOffset : float = 0

signal quarterBeat(beatNumber : int)
signal eighthBeat(beatNumber : float)
signal buttonPressed(successfulQuarterNote: bool, successfulEigthNote: bool, nextQuarterNote : float)

var currentBeat : int = 0
var currentOffset : float = 0
var m_lastOffset : float = 0

func _process(delta: float) -> void:
	# get the current position of the music
	currentOffset = getCurrentBeatPosition()
	
	# check if a quarter note just happend
	if(currentOffset < m_lastOffset):
		quarterBeat.emit(currentBeat)
	# check if an eighth note just happened
	elif(m_lastOffset < 0.5 && currentOffset > 0.5):
		eighthBeat.emit(currentBeat + 0.5)
	
	# check if the player pressed the button
	if(Input.is_action_just_pressed("ui_accept")):
		buttonPressed.emit(
			currentOffset > 1 - allowedOffset && currentOffset < 1, # check if the player was within the range of a quarter note
			currentOffset > 0.5 - allowedOffset && currentOffset < 0.5, # check if the player was within the range of an eigth note
			currentBeat + 1 # the next quarter note
		)
	# store the offset this frame to be referenced next frame
	m_lastOffset = currentOffset


# returns the percentage through the beat between 0 and 1
# ex) 0 = on the quarter beat, 0.5 = on the 8th beat 
func getCurrentBeatPosition() -> float:
	var currentPosition = $"..".get_playback_position() + callibratedOffset
	var offset = floatMod(currentPosition, 60.0/(bpm as float))
	var offsetAdjusted = offset / (60.0 / bpm as float)
	
	# if the beat just rolled over a quarter beat, update the current beat
	if(offsetAdjusted < m_lastOffset):
		currentBeat = floor(currentPosition / (60.0 / bpm as float)) + 1
		print("current beat: ", currentBeat)
	
	return offsetAdjusted


# acts as the % operator but woks on floating point number
func floatMod(a : float, b : float) -> float:
	while(a > b):
		a -= b
	return a
