extends Item

#level of bounciness and wall bounciness

func _init():
	item_name = "orphan"
	value = 265

#this code is repeated for every single interactable item
func _physics_process(delta: float):
	handle_bounce(delta)
	

func explode():
	$exploded.play()
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false

func fucking_die():
	$AudioStreamPlayer3D.play()
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false
	return item_name

func _on_audio_stream_player_3d_finished() -> void:
	queue_free()

	
func _on_exploded_finished() -> void:
	queue_free()
