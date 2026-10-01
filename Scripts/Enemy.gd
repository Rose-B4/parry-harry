extends Node2D
class_name Enemy


@export var targetAttackBeat : float = 8.0 

func _ready() -> void:
	$"../AudioStreamPlayer2D/BeatTracker".quarterBeat.connect(_on_quarter_beat)
	$"../AudioStreamPlayer2D/BeatTracker".buttonPressed.connect(_on_button_pressed)

func Die() -> void:
	queue_free()
	print(name, "died")
	pass
	


func PlayAttackIndicator() -> void:
	print(name, " is starting an attack")
	modulate = Color.YELLOW
	$AnimationPlayer.current_animation = "ChargeAttack"

func _on_quarter_beat(beatNumber: int) -> void:
	if (beatNumber + 1 == targetAttackBeat):
		PlayAttackIndicator()
	if(beatNumber == targetAttackBeat):
		$"../ParryHarry".takeDamage(1)


func _on_button_pressed(successfulQuarterNote: bool, successfulEigthNote: bool, nextQuarterNote: float) -> void:
	print("player pressed button.\nQuarter: ", successfulQuarterNote, "\nEigth: ", successfulEigthNote, "\nNext Beat: ", nextQuarterNote)
	if(nextQuarterNote == targetAttackBeat && successfulQuarterNote):
		var scoreManager := get_tree().get_first_node_in_group("score_manager") as ScoreManager
		if scoreManager:
			scoreManager.registerParry()
		Die()
