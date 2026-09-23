extends Node2D
class_name Player

signal healthChanged(newHealth: int)
signal died

@export var maxHealth : int = 100

var health : int = maxHealth

func _ready() -> void:
	health = maxHealth

func takeDamage(amount: int) -> void:
	health -= amount
	healthChanged.emit(health)
	if health <= 0:
		died.emit()
