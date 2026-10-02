extends Node
class_name BeatTracker


@export var bpm : float = 120

@export var allowedOffset : float = 0.5
@export var allowedPerfectOffset : float = 0.25

@export var callibratedOffset : float = 0

signal quarterBeat(beatNumber : int)
signal buttonPressed(successfulQuarterNote: bool, perfectParry: bool, nextQuarterNote : int)

var currentBeat : int = 0
var currentOffset : float = 0
var m_lastOffset : float = 0

func _process(delta: float) -> void:
	# get the current position of the music
	getCurrentBeatPosition()
	
	# check if the player pressed the button
	if(Input.is_action_just_pressed("ui_accept")):
		var successfulParryTiming : bool = currentOffset > 1 - allowedOffset && currentOffset < 1
		var perfectParryTiming : bool = currentOffset > 1 - allowedPerfectOffset && currentOffset < 1
		buttonPressed.emit(
			successfulParryTiming, # check if the player was within the range of a quarter note
			perfectParryTiming, #check if the player was withn the perfect parry range
			currentBeat + 1 # the next quarter note
		)
		if(perfectParryTiming):
			print("player pressed a perfect parry")
			SFX.PlaySound("")
		elif(successfulParryTiming):
			print("player parried")
			SFX.PlaySound("")
		
	# store the offset this frame to be referenced next frame
	m_lastOffset = currentOffset


## returns the percentage through the beat between 0 and 1
## (ex) 0 = on the quarter beat, 0.5 = on the 8th beat 
func getCurrentBeatPosition() -> void:
	var currentPosition = $"..".get_playback_position() + callibratedOffset # get the position in the track relative to the player's calibrated offset
	var offset = floatMod(currentPosition, 60.0/(bpm as float)) # reduce the number down to just the distance between beats
	currentOffset = offset / (60.0 / bpm as float) # reduce the number down to a value between 0 and 1
	
	# if the beat just rolled over a quarter beat, update the current beat and emmit it
	if(currentOffset < m_lastOffset):
		currentBeat = floor(currentPosition / (60.0 / bpm as float)) + 1
		print("-------------------------------\n\n-------------------------------\ncurrent beat: ", currentBeat)
		quarterBeat.emit(currentBeat)


## acts as the % operator but woks on floating point number
func floatMod(a : float, b : float) -> float:
	while(a > b):
		a -= b
	return a
