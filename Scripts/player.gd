extends Node2D
class_name Player

signal healthChanged(newHealth: int)
signal died
signal damaged # fired every time the player gets hit (a missed parry)

# Each point of health is one hat in the HUD
@export var maxHealth : int = 4

var health : int = maxHealth
var isDead : bool = false

func _ready() -> void:
	health = maxHealth

func takeDamage() -> void:
	print("player took damage")
	health -= 1
func takeDamage(amount: int) -> void:
	if isDead:
		return
	health = max(health - amount, 0)
	damaged.emit()
	healthChanged.emit(health)
	if health <= 0:
		isDead = true
		died.emit()
