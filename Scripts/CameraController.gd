extends Camera2D

@export var startZoomOnBeat : int
@export var endZoomOnBeat : int
@export var zoomInSpeed : float = 0.01
@export var zoomOutSpeed : float = 0.02

var isZoomingIn : bool = false 

func _ready() -> void:
	%BeatTracker.quarterBeat.connect(_on_quarter_beat)
	
func _on_quarter_beat(beatNumber: int) -> void:
	if(beatNumber == startZoomOnBeat):
		isZoomingIn = true
	elif(beatNumber == endZoomOnBeat):
		isZoomingIn = false
		
		
func _physics_process(delta: float) -> void:
	if(isZoomingIn):
		zoom = zoom.slerp(Vector2.ONE * 1.5, zoomInSpeed)
	else:
		zoom = zoom.slerp(Vector2.ONE, zoomOutSpeed)
		
