extends CanvasLayer
class_name GameOverScreen

## Fades the screen to black when the player dies, then shows
## "GAME OVER" and a Retry button that restarts the level.

@export var player : Player
@export var music : AudioStreamPlayer2D
@export var scoreManager : ScoreManager
@export var fadeDuration : float = 1.5

@onready var m_fade : ColorRect = $Fade
@onready var m_content : Control = $Content
@onready var m_retryButton : Button = $Content/RetryButton
@onready var m_scoreLabel : Label = $Content/ScoreLabel

func _ready() -> void:
	# keep running while the game is paused so the button still works
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	m_fade.modulate.a = 0.0
	m_content.modulate.a = 0.0
	m_retryButton.pressed.connect(_on_retry_pressed)
	if player:
		player.died.connect(showGameOver)
	else:
		push_warning("GameOverScreen has no player assigned")


func showGameOver() -> void:
	if visible:
		return
	visible = true
	m_retryButton.disabled = true
	if scoreManager:
		m_scoreLabel.text = "Score: %d\nBest Streak: %d" % [scoreManager.score, scoreManager.bestStreak]
	else:
		m_scoreLabel.hide()

	var tween := create_tween()
	# fade the screen to black (and the music out alongside it)
	tween.tween_property(m_fade, "modulate:a", 1.0, fadeDuration)
	if music:
		tween.parallel().tween_property(music, "volume_db", -40.0, fadeDuration)
	# then fade in the Game Over text + Retry button
	tween.tween_property(m_content, "modulate:a", 1.0, 0.5)
	tween.tween_callback(_on_fade_finished)


func _on_fade_finished() -> void:
	if music:
		music.stop()
	get_tree().paused = true
	m_retryButton.disabled = false
	m_retryButton.grab_focus()


func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _unhandled_input(event: InputEvent) -> void:
	if(!event.is_pressed()):
		return
	if(!m_retryButton.disabled):
		_on_retry_pressed()
