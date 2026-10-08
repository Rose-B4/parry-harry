extends RichTextLabel

@export var charactersPerSecond : int = 30

var isSkippingDialog : bool = false

signal dialogProgressed

func TypeText(newText : String) -> void:
	isSkippingDialog = false
	$"../Label".visible = false
	text = ""
	for i in newText:
		text += i
		if(!isSkippingDialog):
			await get_tree().create_timer(1.0/charactersPerSecond).timeout
	$"../Label".visible = true
	await dialogProgressed


func _unhandled_input(event) -> void:
	if(event.is_pressed()):
		isSkippingDialog = true
		dialogProgressed.emit()
	

func _ready() -> void:
	$"../AnimationPlayer".current_animation = "flashButton"
	await TypeText("This game is intended to be\nexperienced with audio.")
	await TypeText("10 years after the infamous necromancer, Bobby Bones, unleashed his army\nupon the world...")
	await TypeText("A lone ronin stands, nonchalantly, in the\nface of evil, protecting humanity from\nthe oddly rhythmic hordes...")
	await TypeText("You are Harry...")
	await TypeText("and for humanity's sake...\nYOU MUST PARRY...")
	get_tree().change_scene_to_file("res://Scenes/MainScene.tscn")
