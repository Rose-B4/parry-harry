extends Node2D
class_name Enemy

@export var targetAttackBeats : Array[int]

const moveAmountX : float = 65
const moveAmountY : float = 37

#var beatsToEnterScreen : int = 4
var beatsToApproachPlayer : int = 8
#var beatsToWaitOnScreen : int = 4

var targetMovementBeats : Array[int]

var health : int # will be set later in the ready function
var wasParriedThisBeat : bool = false

enum PositionX {LEFT, RIGHT}
var startPosX : PositionX
enum PositionY {TOP, BOTTOM}
var startPosY : PositionY

var niceLabel = preload("res://Scenes/nice_label.tscn")
var perfectLabel = preload("res://Scenes/perfect_label.tscn")

func _ready() -> void:
	%BeatTracker.quarterBeat.connect(_on_quarter_beat)
	%BeatTracker.buttonPressed.connect(_on_button_pressed)
	targetAttackBeats.sort()
	health = targetAttackBeats.size()
	GetStartingPosition()
	generateMovementBeatMap()
	GoToStartingPos()

## sets the enemies' starting position based on which note their first attack is on
func GetStartingPosition():
	match targetAttackBeats[0] % 4:
		1:
			startPosX = PositionX.LEFT
			startPosY = PositionY.TOP
		2:
			startPosX = PositionX.RIGHT
			startPosY = PositionY.TOP
		3:
			startPosX = PositionX.RIGHT
			startPosY = PositionY.BOTTOM
		0:
			startPosX = PositionX.LEFT
			startPosY = PositionY.BOTTOM
	#if(startPosX == PositionX.LEFT):
		#$AnimatedSprite2D.scale.x *= -1

func generateMovementBeatMap() -> void:
	var startPos : int = targetAttackBeats[0]
	# create the moves for the enemy to approach the player from the enemy line
	for i in range(startPos - beatsToApproachPlayer - 1, startPos - 1):
		targetMovementBeats.append(i)
	# create the moves for the enemy to come in from off screen and join the enemy line
	#for i in range(startPos - (beatsToApproachPlayer + beatsToWaitOnScreen + beatsToEnterScreen) - 1, startPos - (beatsToApproachPlayer + beatsToWaitOnScreen) - 1):
		#targetMovementBeats.append(i)

func GoToStartingPos() -> void:
	match startPosX:
		PositionX.LEFT:
			position.x = -%ScreenRightBound.position.x
		PositionX.RIGHT:
			position.x = %ScreenRightBound.position.x
	match startPosY:
		PositionY.TOP:
			position.y = %ScreenUpperBound.position.y
		PositionY.BOTTOM:
			position.y = -%ScreenUpperBound.position.y

#region charge ups and attacks
## checks if the enemy should wait, charge an attack, or run an attack
func _on_quarter_beat(beatNumber: int) -> void:
	# check if the enemy will attack next turn
	if (targetAttackBeats.has(beatNumber + 1)):
		PlayAttackIndicator()
	
	# check if the enemy will attack this turn
	if(targetAttackBeats.has(beatNumber)):
		PlayAttack()
		
	# check if the enemy was supposed to move this frame
	if(targetMovementBeats.has(beatNumber)):
		ProcessMovement()
		
	# check if the enemy has finished all of its attacks. if so, kill it
	if(beatNumber == targetAttackBeats.max() && $AnimationPlayer.current_animation != "Die"):
		Die()
		
	# reset that the enemy has not yet been parried this beat
	wasParriedThisBeat = false

## checks which posX the enemy was supposed to move and moves them in that posX
func ProcessMovement() -> void:
	match startPosX:
		PositionX.LEFT:  
			position.x += moveAmountX
		PositionX.RIGHT:
			position.x -= moveAmountX
	match startPosY:
		PositionY.TOP:
			position.y += moveAmountY
		PositionY.BOTTOM:
			position.y -= moveAmountY

## plays the attack start up animation
func PlayAttackIndicator() -> void:
	print(name, " is attacking")
	$AnimationPlayer.current_animation = "ChargeAttack"

func PlayAttack() -> void:
	if(!wasParriedThisBeat):
		%ParryHarry.takeDamage(1)
		SFX.PlaySound("res://Audio/enemyAttack.ogg")
	$AnimationPlayer.current_animation = "RESET"
#endregion

#region parry system
## runs when the player presses parry. checks if the enemy is attacking this turn and if so, it takes damage
func _on_button_pressed(successfulQuarterNote: bool, perfectParry: bool, nextQuarterNote: int) -> void:
	if(wasParriedThisBeat):
		return
	if(targetAttackBeats.has(nextQuarterNote) && successfulQuarterNote):
		GetParried(perfectParry)

## reduced the enemys health by one and checks if it should die now
func GetParried(perfect: bool = false) -> void:
	health -= 1
	wasParriedThisBeat = true
	var scoreManager := get_tree().get_first_node_in_group("score_manager") as ScoreManager
	if scoreManager:
		scoreManager.registerParry(perfect)
	if(health <= 0):
		Die()
	
	# create nice / perfect popup
	var newEffect
	if(perfect):
		SFX.PlaySound("res://Audio/perfparry.ogg", -3)
		newEffect = perfectLabel.instantiate()
	else:
		SFX.PlaySound("res://Audio/parry.ogg", -3)
		newEffect = niceLabel.instantiate()
	newEffect.position = position
	get_tree().root.add_child(newEffect)
	
	# turn harry to face this enemy
	(%ParryHarry/Sprite2D as Sprite2D).flip_h = startPosX == PositionX.LEFT

## plays the death animation
func Die() -> void:
	$AnimationPlayer.current_animation = "Die"
	print(name, " died")
	
## called via the animation player to signal that the enemy has finished its death animation
func FinishDeathAnim() -> void:
	queue_free()

#endregion
