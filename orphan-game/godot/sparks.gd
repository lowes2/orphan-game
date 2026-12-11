extends GPUParticles3D


@export var smaller_explosion : GPUParticles3D


func _ready():
	emitting = true
	smaller_explosion.emitting = true


func _on_finished() -> void:
	queue_free()
