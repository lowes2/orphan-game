extends Node3D

@export var door_anim : AnimationPlayer
@export var audio : AudioStreamPlayer3D
var anim_name = "open_CC"
var open = false


func interact():
	if not open:
		open = true
		print("open sesame")
		var player_pos = get_viewport().get_camera_3d().global_position
		var side = global_basis.x.dot(player_pos - global_position)
		#plays a clockwise or counterclockwise animation based on the dot
		#product between the palyer and the door
		#for more information on dot products, see the following:
		#https://en.wikipedia.org/wiki/Dot_product
		if side <= 0:
			anim_name = "open_CC"
		else:
			anim_name = "open_CCW"
		
		door_anim.play(anim_name)
		#ok so wheenver 
	elif open:
		open = false
		print("close sesame")
		door_anim.play_backwards(anim_name)
