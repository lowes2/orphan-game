extends Item




## MAHIR CAN WE MAKE THIS A SUPERCLASS OR SM 


func _init():
	heal = 15
	item_name = "pills"


func use(player: Node3D):
	print("healing player")
	player.heal(heal)

func explode():
	$exploded.play()
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false

func fucking_die():
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false
	return item_name

func _on_audio_stream_player_3d_finished() -> void:
	queue_free()


func _on_exploded_finished() -> void:
	queue_free()
