extends CanvasLayer

var songHasStarted : bool = false

var  wasFullClear : bool = false

var clearScreenStarted : bool = false

func _process(delta: float) -> void:
	if(!songHasStarted && (%AudioStreamPlayer2D as AudioStreamPlayer2D).playing):
		songHasStarted = true
	if(songHasStarted && !(%AudioStreamPlayer2D as AudioStreamPlayer2D).playing && (%ParryHarry as Player).health != 0):
		ShowClearScreen()


func ShowClearScreen() -> void:
	if(clearScreenStarted):
		return
	clearScreenStarted = true
	visible = true
	if((%ParryHarry as Player).health == (%ParryHarry as Player).maxHealth):
		wasFullClear = true
		$Control/StageClearText.text = "FULL CLEAR!"
	$AnimationPlayer.current_animation = "stageClear"
	SFX.PlaySound("res://Audio/closingThing.ogg")
	
func PlaySFX() -> void:
	if(wasFullClear):
		SFX.PlaySound("res://Audio/fullClear.ogg")
	else:
		SFX.PlaySound("res://Audio/clear.ogg")
	
func GoToGameOver():
	#queue_free()
	%GameUI/GameOverScreen.showGameOver(true)
	SFX.PlaySound("res://Audio/endScreen.ogg")
