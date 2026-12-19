class_name Trap
extends Area3D

@export var damage : int = 15
@export var penalty : int = 15
@export var knockback_strength = 8
@export var knockback_up = 8
@export var collider: CollisionShape3D

func trigger(body: Node3D):
	pass
	
func disarm():
	collider.disabled = true

func _on_body_entered(body: Node3D) -> void:
	#traps should trigger on certain items
	if not body.is_in_group("trappable"):
		return
	print("Triggering trap")
	trigger(body)
	queue_free()
