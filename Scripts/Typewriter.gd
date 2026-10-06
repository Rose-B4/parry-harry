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
	await TypeText("Your name is Harry, and you MUST parry")
	await TypeText("This is the second dialog box")
	await TypeText("This is the third")
	await TypeText("And the last")
	get_tree().change_scene_to_file("res://Scenes/MainScene.tscn")
