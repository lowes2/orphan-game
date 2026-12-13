extends Node3D

@export var player : AudioStreamPlayer3D
@export var player_loop : AudioStreamPlayer3D
@export var anim_player : AnimationPlayer
#implement name -> song choice later
func play_song(song_name: String):
	#replace with song_name
	anim_player.play("breaking and entering")
 

#make loop work pretty pls
func _on_song_loop_finished() -> void:
	player_loop.play()
