extends Item

#level of bounciness and wall bounciness
@export var cakedness = .6
@export var wall_cakedness = 0.5
@export var gravity = 18
@export var air_drag = 1
#friction (i got tired man ok)
@export var frick_deez_nuts = 15.0
@export var stop_speed = 1.5
@export var health_replenished = 15
var value = 15

## MAHIR CAN WE MAKE THIS A SUPERCLASS OR SM 

func _physics_process(delta: float):
	
	if not is_on_floor():
		velocity.y -= gravity * delta
		velocity.x = move_toward(velocity.x, 0.0, air_drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, air_drag * delta)
	
	var collision = move_and_collide(velocity * delta)
	if collision == null:
		return
		
		
	var normal = collision.get_normal()
	
	#if the dot product of the collision and the vector for UP is above a certain threshold, we're on the floor
	if normal.dot(Vector3.UP) > 0.7:
		#don't bounce if we're below the required stop speed
		if absf(velocity.y) < stop_speed:
			velocity.y = 0.0
			velocity.x = move_toward(velocity.x, 0.0, frick_deez_nuts * delta)
			velocity.z = move_toward(velocity.z, 0.0, frick_deez_nuts * delta)
		else:
			velocity = velocity.bounce(normal) * cakedness
	else:
		velocity = velocity.bounce(normal) * wall_cakedness

func use(player: Node3D):
	print("healing player")
	player.heal(health_replenished)

func explode():
	$exploded.play()
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false

func fucking_die():
	$CollisionShape3D.disabled = true
	$AnimatedSprite3D.visible = false
	return item_name

func _on_audio_stream_player_3d_finished() -> void:
	queue_free()


func _on_exploded_finished() -> void:
	queue_free()

func _ready():
	item_name = "pills"
	super()
