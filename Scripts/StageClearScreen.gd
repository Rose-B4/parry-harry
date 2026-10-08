extends CanvasLayer

var songHasStarted : bool = false

func _process(delta: float) -> void:
	if(!songHasStarted && (%AudioStreamPlayer2D as AudioStreamPlayer2D).playing):
		songHasStarted = true
	if(songHasStarted && !(%AudioStreamPlayer2D as AudioStreamPlayer2D).playing && (%ParryHarry as Player).health != 0):
		ShowClearScreen()


func ShowClearScreen() -> void:
	visible = true
	if((%ParryHarry as Player).health == (%ParryHarry as Player).maxHealth):
		$Control/StageClearText.text = "FULL CLEAR!"
	$AnimationPlayer.current_animation = "stageClear"
	
	
func GoToGameOver():
	#queue_free()
	%GameUI/GameOverScreen.showGameOver(true)
