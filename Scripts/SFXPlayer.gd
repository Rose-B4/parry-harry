extends Node


var currentSFX = []

func PlaySound(sound: String, volume_db:=0.0, pitch_scale:=1.0, max_polyphony:=1, bus:="Master"):
	# instantiate the audio emitter
	var soundinstance = AudioStreamPlayer.new()
	add_child(soundinstance)
	# set the parameters of the audio emitter
	soundinstance.stream = load(sound)
	soundinstance.bus = bus
	soundinstance.volume_db = volume_db
	soundinstance.pitch_scale = pitch_scale
	soundinstance.max_polyphony = max_polyphony
	soundinstance.process_mode = Node.PROCESS_MODE_ALWAYS
	# play the sound
	soundinstance.play()
	currentSFX.append(soundinstance)
	await soundinstance.finished
	if(soundinstance):
		currentSFX.erase(soundinstance)
		soundinstance.queue_free()

func StopAllSounds():
	for sound in currentSFX:
		(sound as AudioStreamPlayer).stop()
	currentSFX = []
