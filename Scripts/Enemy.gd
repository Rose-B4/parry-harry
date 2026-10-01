extends Node2D
class_name Enemy


@export var targetAttackBeats : Array[int]

var health : int # will be set later in the ready function
var wasParriedThisBeat : bool = false

func _ready() -> void:
	$"../AudioStreamPlayer2D/BeatTracker".quarterBeat.connect(_on_quarter_beat)
	$"../AudioStreamPlayer2D/BeatTracker".buttonPressed.connect(_on_button_pressed)
	health = targetAttackBeats.size()

#region charge ups and attacks
## checks if the enemy should wait, charge an attack, or run an attack
func _on_quarter_beat(beatNumber: int) -> void:
	# check if the enemy will attack next turn
	if (targetAttackBeats.has(beatNumber + 1)):
		PlayAttackIndicator()
	
	# check if the enemy will attack this turn
	if(targetAttackBeats.has(beatNumber)):
		PlayAttack()
		
	# check if the enemy has finished all of its attacks. if so, kill it
	if(beatNumber == targetAttackBeats.max() && $AnimationPlayer.current_animation != "Die"):
		Die()
		
	# reset that the enemy has not yet been parried this beat
	wasParriedThisBeat = false


## plays the attack start up animation
func PlayAttackIndicator() -> void:
	print(name, " is attacking")
	$AnimationPlayer.current_animation = "ChargeAttack"

func PlayAttack() -> void:
	if(!wasParriedThisBeat):
		$"../ParryHarry".takeDamage()
	$AnimationPlayer.current_animation = "RESET"
#endregion

#region parry system
## runs when the player presses parry. checks if the enemy is attacking this turn and if so, it takes damage
func _on_button_pressed(successfulQuarterNote: bool, nextQuarterNote: int) -> void:
	if(targetAttackBeats.has(nextQuarterNote) && successfulQuarterNote):
		GetParried()

## reduced the enemys health by one and checks if it should die now
func GetParried() -> void:
	health -= 1
	wasParriedThisBeat = true
	if(health <= 0):
func _on_button_pressed(successfulQuarterNote: bool, successfulEigthNote: bool, nextQuarterNote: float) -> void:
	print("player pressed button.\nQuarter: ", successfulQuarterNote, "\nEigth: ", successfulEigthNote, "\nNext Beat: ", nextQuarterNote)
	if(nextQuarterNote == targetAttackBeat && successfulQuarterNote):
		var scoreManager := get_tree().get_first_node_in_group("score_manager") as ScoreManager
		if scoreManager:
			scoreManager.registerParry()
		Die()

## plays the death animation
func Die() -> void:
	$AnimationPlayer.current_animation = "Die"
	print(name, " died")
	
## called via the animation player to signal that the enemy has finished its death animation
func FinishDeathAnim() -> void:
	queue_free()

#endregion
