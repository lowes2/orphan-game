extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.play_song("breaking_and_entering")
		queue_free()
