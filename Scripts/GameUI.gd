extends CanvasLayer
class_name GameUI

## Drop-in UI prefab for a level: hat health bar, score/combo display,
## the score manager, and the Game Over screen.
## Just add GameUI.tscn to a level and assign the Player and Music below.

@export var player : Player
@export var music : AudioStreamPlayer2D

@onready var scoreManager : ScoreManager = $ScoreManager


# _enter_tree runs before the children's _ready, so the references are
# handed down in time for each child to connect its signals.
func _enter_tree() -> void:
	if player == null:
		push_warning("GameUI has no player assigned")
	if music == null:
		push_warning("GameUI has no music assigned")

	var manager := $ScoreManager as ScoreManager
	manager.player = player

	($HealthBar as HealthBar).player = player
	($ScoreDisplay as ScoreDisplay).scoreManager = manager

	var gameOver := $GameOverScreen as GameOverScreen
	gameOver.player = player
	gameOver.music = music
	gameOver.scoreManager = manager
