extends Node
class_name BeatTracker

@export var bpm : float = 120

@export var allowedOffset : float = 0.5
@export var allowedPerfectOffset : float = 0.25

@export var callibratedOffset : float = 0

signal quarterBeat(beatNumber : int)
signal buttonPressed(successfulQuarterNote: bool, perfectParry: bool, nextQuarterNote : int)
signal buttonMissed(wasEarly : bool, enemyIsAttacking : bool)

var currentBeat : int = 0
var currentOffset : float = 0
var m_lastOffset : float = 0

var enemyWillAttackNextBeat : bool = false

var beatsSinceLastParry : float = 10.0
@export var attackCooldownInBeats : float = 0.25

func _process(delta: float) -> void:
	if(!%AudioStreamPlayer2D.playing):
		return
	# get the current position of the music
	getCurrentBeatPosition()
	
	if(m_lastOffset > currentOffset):
		beatsSinceLastParry += (1 - m_lastOffset) + currentOffset
	else:
		beatsSinceLastParry += currentOffset - m_lastOffset
	
	# store the offset this frame to be referenced next frame
	m_lastOffset = currentOffset

# runs when the player presses any key
func _unhandled_key_input(event) -> void:
	# make sure the player pressed a key down instead of releasing the key
	if(!event.is_pressed()):
		return
	# check if the attack is in cooldown
	if(beatsSinceLastParry < attackCooldownInBeats):
		return
	
	beatsSinceLastParry = 0
	
	var successfulParryTiming : bool = currentOffset > 1 - allowedOffset && currentOffset < 1
	var perfectParryTiming : bool = currentOffset > 1 - allowedPerfectOffset && currentOffset < 1
	
	# if the player pressed the button with the wrong timing, emit that they missed
	if(!successfulParryTiming):
		var splitBetweenEarlyAndLate = (1.0-allowedOffset)/2
		var wasEarly : bool = currentOffset > splitBetweenEarlyAndLate
		buttonMissed.emit(wasEarly, true)
		
	# if the player pressed the right timing on an attack with no enemies, emit that they missed
	elif(successfulParryTiming && !enemyWillAttackNextBeat):
		buttonMissed.emit(false, false)
	
	
	buttonPressed.emit(
		successfulParryTiming, # check if the player was within the range of a quarter note
		perfectParryTiming, #check if the player was withn the perfect parry range
		currentBeat + 1 # the next quarter note
	)
	
	
	
	if(perfectParryTiming):
		print("player pressed a perfect parry")
	elif(successfulParryTiming):
		print("player parried")
		

## returns the percentage through the beat between 0 and 1
## (ex) 0 = on the quarter beat, 0.5 = on the 8th beat 
func getCurrentBeatPosition() -> void:
	var currentPosition = $"..".get_playback_position() + callibratedOffset # get the position in the track relative to the player's calibrated offset
	var offset = floatMod(currentPosition, 60.0/(bpm as float)) # reduce the number down to just the distance between beats
	currentOffset = offset / (60.0 / bpm as float) # reduce the number down to a value between 0 and 1
	
	# if the beat just rolled over a quarter beat, update the current beat and emmit it
	if(currentOffset < m_lastOffset):
		enemyWillAttackNextBeat = false
		currentBeat = floor(currentPosition / (60.0 / bpm as float)) + 1
		print("-------------------------------\n\n-------------------------------\ncurrent beat: ", currentBeat)
		quarterBeat.emit(currentBeat)


## acts as the % operator but woks on floating point number
func floatMod(a : float, b : float) -> float:
	while(a > b):
		a -= b
	return a
