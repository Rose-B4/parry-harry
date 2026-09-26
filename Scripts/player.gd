extends Node2D
class_name Player

signal healthChanged(newHealth: int)
signal died

@export var maxHealth : int = 100

var health : int = maxHealth

func _ready() -> void:
	health = maxHealth

func takeDamage() -> void:
	print("player took damage")
	health -= 1
	healthChanged.emit(health)
	if health <= 0:
		died.emit()
