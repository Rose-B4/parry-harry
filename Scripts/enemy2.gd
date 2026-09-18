extends Sprite2D

class_name Enemy2

@export var targetAttackBeat : int = 4
@export var beatTrackerPath : NodePath = "../AudioStreamPlayer2D/BeatTracker"

var isTelegraphing = false

var isAttackWindowOpen : bool = false

var beatTracker : BeatTracker

func _ready() -> void:
	beatTracker = get_node(beatTrackerPath)
	beatTracker.quarterBeat.connect(_on_quarter_beat)


func _process(delta: float) -> void:
	if(isTelegraphing):
		modulate = Color.YELLOW
	else:
		if(modulate != Color.RED):
			modulate = Color.WHITE
		
	if(beatTracker.currentBeat % targetAttackBeat == 0 && beatTracker.currentOffset < beatTracker.allowedOffset) || (beatTracker.currentBeat % targetAttackBeat == targetAttackBeat - 2 && beatTracker.currentOffset > beatTracker.allowedOffset):
		isAttackWindowOpen = true
	else:
		isAttackWindowOpen = false

func _on_quarter_beat():
	if beatTracker.currentBeat % targetAttackBeat != 0:
		position.x -= 250
	else:
		position.x = 1000
		
	if(beatTracker.currentBeat % targetAttackBeat == targetAttackBeat - 2):
		isTelegraphing = true
	else:
		isTelegraphing = false
		
# Called by ParrySystem when the player successfully parries during this window.
func getParried() -> void:
	if isAttackWindowOpen:
		isAttackWindowOpen = false
		print("parried")
		position.x = 1000
		$"../ParryParticle".Play()
		$AudioStreamPlayer2D.play()
		modulate = Color.RED
		await get_tree().create_timer(0.25).timeout
		modulate = Color.WHITE
		#attackParried.emit()
		#_scheduleNextAttack()
		#position.x = rightPosition
