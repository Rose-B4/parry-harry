extends VBoxContainer
class_name ScoreDisplay

## Shows the combo (streak), multiplier and score, stacked and centered at the bottom of the HUD.

@export var scoreManager : ScoreManager
@export var multiplierColors : Array[Color] = [
	Color.WHITE,                    # x1
	Color(0.1, 0.9, 0.9, 1.0),     # x2
	Color(0.4, 1.0, 0.4),           # x3
	Color(0.85, 0.45, 1.0),         # x4
]

@onready var m_scoreLabel : Label = $ScoreLabel
@onready var m_multiplierLabel : Label = $MultiplierLabel
@onready var m_streakLabel : Label = $StreakLabel

func _ready() -> void:
	if scoreManager == null:
		push_warning("ScoreDisplay has no scoreManager assigned")
		return
	scoreManager.scoreChanged.connect(_on_score_changed)
	scoreManager.streakChanged.connect(_on_streak_changed)
	scoreManager.multiplierChanged.connect(_on_multiplier_changed)
	scoreManager.comboBroken.connect(_on_combo_broken)

	_on_score_changed(scoreManager.score)
	_on_streak_changed(scoreManager.streak)
	_setMultiplierText(scoreManager.multiplier)


func _on_score_changed(newScore: int) -> void:
	m_scoreLabel.text = str(newScore)


func _on_streak_changed(newStreak: int) -> void:
	m_streakLabel.text = "Combo: %d" % newStreak


func _on_multiplier_changed(newMultiplier: int) -> void:
	_setMultiplierText(newMultiplier)
	# pop the multiplier when it goes up
	if newMultiplier > 1:
		_pop(m_multiplierLabel, 1.6)


func _on_combo_broken(_lostStreak: int) -> void:
	# quick red flash so the player notices they lost their combo
	m_multiplierLabel.modulate = Color.RED
	var tween := create_tween()
	tween.tween_property(m_multiplierLabel, "modulate", Color.WHITE, 0.4)


func _setMultiplierText(value: int) -> void:
	m_multiplierLabel.text = "x%d" % value
	var index : int = clamp(value - 1, 0, multiplierColors.size() - 1)
	m_multiplierLabel.add_theme_color_override("font_color", multiplierColors[index])


func _pop(label: Label, amount: float) -> void:
	label.pivot_offset = label.size / 2.0
	label.scale = Vector2(amount, amount)
	var tween := create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
