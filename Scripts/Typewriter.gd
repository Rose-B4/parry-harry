extends RichTextLabel

@export var charactersPerSecond : int = 30

signal dialogProgressed

func TypeText(newText : String) -> void:
	$"../Label".visible = false
	text = ""
	for i in newText:
		text += i
		await get_tree().create_timer(1.0/charactersPerSecond).timeout
	$"../Label".visible = true
	await dialogProgressed


func _unhandled_key_input(event) -> void:
	if(event.is_pressed()):
		dialogProgressed.emit()
	

func _ready() -> void:
	await TypeText("10 years after the infamous necromancer, Bobby Bones, unleashed his army upon the world...")
	await TypeText("A lone ronin stands, nonchalantly, in the face of evil, protecting humanity from the oddly rhythmic hordes...")
	await TypeText("You are Harry...")
	await TypeText("and for humanity's sake, you must parry...")
	get_tree().change_scene_to_file("res://Scenes/MainScene.tscn")
