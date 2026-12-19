extends Node3D

#todo: implement noise cloud later
@export var dirt : GPUParticles3D
@export var explosion : GPUParticles3D

func _ready():
	dirt.emitting = true
	explosion.emitting = true
	$AudioStreamPlayer3D.play()

func _on_dirt_spray_finished() -> void:
	queue_free()
