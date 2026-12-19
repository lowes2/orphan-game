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
		
	
		body.apply_knockback(self, knockback_strength, knockback_up)

	if body.is_in_group("orphan"):
		body.explode()
	#particle class my beloved :heart:
	Particle.create(self, "explosion")
	queue_free()
