extends Node
class_name ScoreManager

## Guitar Hero style scoring.
## Every successful parry adds to your streak. The streak sets your multiplier:
##   0-3 in a row  -> x1
##   4-7 in a row  -> x2
##   8-11 in a row -> x3
##   12+ in a row  -> x4 (stays here until you miss)
## Getting hit (a missed parry) resets the streak and the multiplier back to x1.

signal scoreChanged(newScore: int)
signal streakChanged(newStreak: int)
signal multiplierChanged(newMultiplier: int)
signal comboBroken(lostStreak: int)

@export var player : Player
@export var pointsPerParry : int = 100
@export var parriesPerMultiplier : int = 4
@export var maxMultiplier : int = 4

var score : int = 0
var streak : int = 0
var multiplier : int = 1
var bestStreak : int = 0

func _ready() -> void:
	# enemies find the score manager through this group
	add_to_group("score_manager")
	if player:
		player.damaged.connect(registerMiss)
	else:
		push_warning("ScoreManager has no player assigned")


## Call when the player successfully parries an attack.
func registerParry() -> void:
	if player and player.isDead:
		return
	streak += 1
	bestStreak = max(bestStreak, streak)
	streakChanged.emit(streak)
	_updateMultiplier()

	score += pointsPerParry * multiplier
	scoreChanged.emit(score)


## Call when the player fails to parry (gets hit).
func registerMiss() -> void:
	if streak > 0:
		comboBroken.emit(streak)
	streak = 0
	streakChanged.emit(streak)
	_updateMultiplier()


func _updateMultiplier() -> void:
	var newMultiplier : int = min(1 + streak / parriesPerMultiplier, maxMultiplier)
	if newMultiplier != multiplier:
		multiplier = newMultiplier
		multiplierChanged.emit(multiplier)
