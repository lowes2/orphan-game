extends Trap

func trigger(body: Node3D):
	if body.is_in_group("player"):
		body.take_damage(damage)
		body.increase_suspicion(penalty)
		
	
		body.apply_knockback(self, knockback_strength, knockback_up)

	if body.is_in_group("orphan"):
		body.explode()
	#particle class my beloved :heart:
	Particle.create(self, "explosion")

func disarm():
	super()
	
