extends Node2D
class_name Enemy

## Fires a few beats before an attack window opens 
signal attackTelegraphed

## Fires the instant this attack becomes parry-able 
signal attackWindowOpened

## Fires when the player successfully parries this attack.
signal attackParried

## Fires when the attack window closes without being parried
signal attackLanded(damage: int)

@export var beatTrackerPath : NodePath = "../AudioStreamPlayer2D/BeatTracker"

@export var beatsBetweenAttacks : int = 4   # attack on every 4th beat
@export var telegraphLeadBeats : int = 2    # warn this many beats before the attack lands
@export var attackDamage : int = 10

var beatTracker : BeatTracker
#var beatTracker.currentBeat : int = 1
var nextAttackBeat : int = 0
var isTelegraphed : bool = false
var isAttackWindowOpen : bool = false

@export var moveAmount = 50
@export var rightPosition = 1000

func _ready() -> void:
	beatTracker = get_node(beatTrackerPath)
	beatTracker.quarterBeat.connect(_on_quarter_beat)
	_scheduleNextAttack()

func _process(_delta: float) -> void:
	var offset = beatTracker.currentOffset
	var allowedOffset = beatTracker.allowedOffset

	# True only in the narrow slice right around a beat landing - not the whole beat.
	var nearBeat = offset < allowedOffset || offset > 1.0 - allowedOffset
	# Which beat index that slice belongs to: the one just passed, or the one coming up.
	var targetBeat = beatTracker.currentBeat + 1 if offset > 0.5 else beatTracker.currentBeat

	var shouldBeOpen = nearBeat and targetBeat == nextAttackBeat

	if shouldBeOpen and not isAttackWindowOpen:
		isAttackWindowOpen = true
		attackWindowOpened.emit()
	elif not shouldBeOpen and isAttackWindowOpen:
		isAttackWindowOpen = false
		attackLanded.emit(attackDamage)
		_scheduleNextAttack()

func _scheduleNextAttack() -> void:
	nextAttackBeat = beatTracker.currentBeat + beatsBetweenAttacks
	isTelegraphed = false

func _on_quarter_beat() -> void:
	#beatTracker.currentBeat += 1
	var beatsUntilAttack = nextAttackBeat - beatTracker.currentBeat
	if beatsUntilAttack == telegraphLeadBeats and not isTelegraphed:
		isTelegraphed = true
		attackTelegraphed.emit()
	if(beatsUntilAttack != 0):
		position.x += moveAmount

# Called by ParrySystem when the player successfully parries during this window.
func getParried() -> void:
	if isAttackWindowOpen:
		isAttackWindowOpen = false
		attackParried.emit()
		_scheduleNextAttack()
		position.x = rightPosition
