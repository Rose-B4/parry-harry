extends Node2D


func moveOnBeat():
	position.x += 50
	if(position.x > 1000):
		position.x = 50
