extends Node
class_name ParrySystem

## Fired when the player parries an enemy attack right as it lands.
signal parrySuccess(streak: int)

## Fired when the player presses parry with no live attack window open.
signal parryMissed()

@export var beatTrackerPath : NodePath = "../AudioStreamPlayer2D/BeatTracker"
@export var enemyPath : NodePath = "/Enemy2"

var beatTracker : BeatTracker
@export var enemy : Enemy2
var streak : int = 0

func _ready() -> void:
	beatTracker = get_node(beatTrackerPath)
	#enemy = get_node(enemyPath).get_script() as Enemy2
	beatTracker.buttonPressed.connect(_on_button_pressed)

func _on_button_pressed(_offset: float) -> void:
	if enemy.isAttackWindowOpen:
		streak += 1
		enemy.getParried()
		parrySuccess.emit(streak)
	else:
		streak = 0
		parryMissed.emit()
	
