extends Label
class_name ScoreLabel

@export var scoreTrackerPath : NodePath = ".../ScoreTracker"

var scoreTracker : ScoreTracker

func _ready() -> void:
	scoreTracker = get_node(scoreTrackerPath)
	scoreTracker.scoreChanged.connect(_on_score_changed)
	text = str(scoreTracker.score)

func _on_score_changed(newScore: int) -> void:
	text = str(newScore)
