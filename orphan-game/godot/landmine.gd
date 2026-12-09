extends Area3D

@export var damage : int = 15
@export var penalty : int = 15
@export var knockback_strength = 8
@export var knockback_up = 8

func _on_body_entered(body: Node3D) -> void:
	#traps should trigger on certain items
	if not body.is_in_group("trappable"):
		print("cucked")
		return
		
	if body.is_in_group("player"):
		body.take_damage(damage)
		body.increase_suspicion(penalty)
		var direction = body.global_position - global_position
		direction.y = 0.0
		if direction.length() < 0.01:
			direction = Vector3.BACK
		direction = direction.normalized()
	
		body.apply_knockback(direction * knockback_strength, knockback_up)

	if body.is_in_group("orphan"):
		body.explode()
	
	var explosion = Explosion.create()
	explosion.global_position = global_position
	get_tree().current_scene.add_child(explosion)
	queue_free()
