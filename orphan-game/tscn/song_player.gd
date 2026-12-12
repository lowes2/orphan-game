extends Node3D

@export var player : AudioStreamPlayer3D

#implement name -> song choice later
func play_song(name: String):
	player.play()
