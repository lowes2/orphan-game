extends Item


#implement later: multiple different sprites for junk but all the same
func _init():
	item_name = "junk"

func explode():
	$exploded.play()
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false
	
	
func _on_exploded_finished() -> void:
	queue_free()
