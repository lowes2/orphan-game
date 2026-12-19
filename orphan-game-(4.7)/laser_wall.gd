extends Node3D

@export var lasers : Array[RayCast3D] = []
@export var collider : CollisionShape3D
@export var push_force : int = 7
@export var launch_force : int = 0
#this variable is really abstract because its not connected to a timer or anything 
#its lowk just an arbritrary value
#higher values -> faster recharge time
@export var recharge_speed = 5.0
@export var timer : Timer
var active = true
@export var hum : AudioStreamPlayer3D
@export var fizz : AudioStreamPlayer3D
@export var anim_player : AnimationPlayer

func _on_area_3d_body_entered(body: Node3D) -> void:
	
	if not body.is_in_group("trappable"):
		return
	
	disable_lasers()
	Particle.create(self, "sparks")
	#SFX and lasers turning on is all handled in the animation player
	anim_player.play("power_down")
	anim_player.speed_scale *= (recharge_speed / 10)
	if (body.is_in_group("player")):
		#do damage. lol.
		body.take_damage(15)
		body.increase_suspicion(15)
		#knockback needs the difference of positions between the target and attacker
		#so we pass in self
		body.apply_knockback(self, push_force, launch_force)
		return
	
	body.queue_free()
	
#obvious function (duh) but it iterates through all the lasers
func disable_lasers():
	collider.disabled = true
	active = false
	for ray in lasers:
		ray.visible = false

func enable_lasers():
	collider.disabled = false
	active = true
	for ray in lasers:
		ray.visible = true
	


func _on_hum_finished() -> void:
	if active:
		hum.play()


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	print("finished")
	if anim_name == "power_down":
		print("powering up")
		anim_player.play("power_up")
