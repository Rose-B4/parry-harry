extends Sprite2D
class_name AttackIndicator

# Placeholder visual feedback for an enemy's attack state, until real animations exist.
# Idle -> Telegraph (windup) -> Attack (parry-able) -> back to Idle

@export var enemyPath : NodePath = "../Enemy"

@export var idleColor : Color = Color.WHITE
@export var telegraphColor : Color = Color.YELLOW
@export var attackColor : Color = Color.RED

var enemy : Enemy

func _ready() -> void:
	enemy = get_node(enemyPath)
	enemy.attackTelegraphed.connect(_on_attack_telegraphed)
	enemy.attackWindowOpened.connect(_on_attack_window_opened)
	enemy.attackParried.connect(_on_attack_parried)
	enemy.attackLanded.connect(_on_attack_landed)
	modulate = idleColor

func _on_attack_telegraphed() -> void:
	modulate = telegraphColor

func _on_attack_window_opened() -> void:
	modulate = attackColor

func _on_attack_parried() -> void:
	modulate = idleColor

func _on_attack_landed(_damage: int) -> void:
	modulate = idleColor
