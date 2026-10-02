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
	%BeatTracker.quarterBeat.connect(_on_quarter_beat)

func takeDamage(amount: int) -> void:
	if isDead:
		return
	print("player took ", amount, " damage")
	SFX.PlaySound("res://Audio/harryDmg.ogg")
	health = max(health - amount, 0)
	damaged.emit()
	$CPUParticles2D.emitting = true
	healthChanged.emit(health)
	if health <= 0:
		isDead = true
		died.emit()
		
		
var firstSprite = true
func _on_quarter_beat() -> void:
	pass
	#if(firstSprite):
		#$Sprite2D.texture = 
