extends Node
class_name ScoreTracker

signal scoreChanged(score: int)

@export var parrySystemPath : NodePath = "../ParrySystem"
@export var enemyPath : NodePath = "../Enemy2"

@export var pointsPerParry : int = 100
@export var streakBonusPerHit : int = 10   # extra points per consecutive successful parry

var score : int = 0
var successfulParries : int = 0
var missedParries : int = 0

var parrySystem : ParrySystem
var enemy : Enemy

func _ready() -> void:
	parrySystem = get_node(parrySystemPath)
	enemy = get_node(enemyPath)

	parrySystem.parrySuccess.connect(_on_parry_success)
	# A "miss" here means an attack actually landed on the player - not just an
	# off-beat button press.
	#enemy.attackLanded.connect(_on_attack_landed)

func _on_parry_success(streak: int) -> void:
	successfulParries += 1
	score += pointsPerParry + (streak - 1) * streakBonusPerHit
	scoreChanged.emit(score)

func _on_attack_landed(_damage: int) -> void:
	missedParries += 1
	scoreChanged.emit(score)
