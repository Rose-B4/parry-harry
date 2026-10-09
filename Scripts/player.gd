extends Node2D
class_name Player

signal healthChanged(newHealth: int)
signal died
signal damaged # fired every time the player gets hit (a missed parry)

# Each point of health is one hat in the HUD
@export var maxHealth : int = 4

var health : int = maxHealth
var isDead : bool = false

var earlyPopup = preload("res://Scenes/missEarlyLabel.tscn")
var latePopup = preload("res://Scenes/missLateLabel.tscn")
var missPopup = preload("res://Scenes/miss_label.tscn")

func _ready() -> void:
	health = maxHealth
	%BeatTracker.quarterBeat.connect(_on_quarter_beat)
	%BeatTracker.buttonPressed.connect(_on_button_pressed)
	%BeatTracker.buttonMissed.connect(_on_button_missed)
	

func takeDamage(amount: int) -> void:
	if isDead:
		return
	print("player took ", amount, " damage")
	SFX.PlaySound("res://Audio/harryDmg.ogg")
	health = max(health - amount, 0)
	damaged.emit()
	$CPUParticles2D.emitting = true
	healthChanged.emit(health)
	if health <= 0:
		isDead = true
		died.emit()
		SFX.PlaySound("res://Audio/death.ogg")
		SFX.PlaySound("res://Audio/gameOver.ogg")
		
		
const FRAME_STAND : int = 1
const FRAME_PARRY : int = 2
const FRAME_CROUCH : int = 3

## harry holds parry pose for half beat
@export var parryPoseBeats : float = 0.5

var idleFrame : int = FRAME_STAND
var parryPoseId : int = 0 # bumped on every parry so an older timer can't cut a newer parry pose short

## alternates between standing (odd beats) and crouching (even beats)
func _on_quarter_beat(beatNumber : int) -> void:
	idleFrame = FRAME_STAND if beatNumber % 2 == 1 else FRAME_CROUCH
	if parryPoseId == 0:
		$Sprite2D.frame = idleFrame

## shows the parry pose for a moment, then returns to the beat pose
func _on_button_pressed(_successful: bool, _perfect: bool, _nextQuarterNote: int) -> void:
	if isDead:
		return
	parryPoseId += 1
	var myId := parryPoseId
	$Sprite2D.frame = FRAME_PARRY
	var holdTime : float = parryPoseBeats * 60.0 / float(%BeatTracker.bpm)
	await get_tree().create_timer(holdTime).timeout
	if myId == parryPoseId:
		parryPoseId = 0
		$Sprite2D.frame = idleFrame
	$Sprite2D.flip_h = (_nextQuarterNote % 4 == 0 || _nextQuarterNote % 4 == 1)

func _on_button_missed(wasEarly : bool, enemyWillAttack : bool):
	var newEffect
	if(wasEarly):
		newEffect = earlyPopup.instantiate()
	else:
		newEffect = latePopup.instantiate()
	if(!enemyWillAttack):
		newEffect = missPopup.instantiate()
	get_tree().root.add_child(newEffect)
	damaged.emit()
	SFX.PlaySound("res://Audio/miss.ogg")
	
