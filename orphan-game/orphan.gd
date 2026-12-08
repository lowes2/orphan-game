extends CharacterBody3D

@export var player : CharacterBody3D


func fucking_die():
	$AudioStreamPlayer3D.play()
	$AnimatedSprite3D.visible = false
	

func _on_audio_stream_player_3d_finished() -> void:
	queue_free()
