extends CharacterBody3D

#region HEALTH / DAMAGE
@export_category("HEALTH")
@export var max_health : int = 100
@export var current_health : int = 100
signal health_changed(current: int, maximum:int)

var knockback_velocity = Vector3.ZERO
@export var knockback_decay = 12.0

@export var max_suspicion : int = 100
var current_suspicion = 0
signal sus_changed(current: int, maximum: int)
#endregion

#region STAMINA
@export_category("STAMINA")
@export var max_stamina : float=100.0
@export var stamina_drain : float= 25.0
@export var stamina_regen : float=10.0
@export var regen_delay : float=2.0
@export var min_stamina_to_sprint : float = 15.0
@export var stamina_recover_threshold: float = 20.0

var current_stamina : float
var regen_timer : float=0.0
var exhausted : bool = false
signal stamina_changed(current:float, maximum:float)
#endregion

#region MOVEMENT VARIABLES

## The settings for the character's movement and feel.
@export_category("Character")
## The speed that the character moves at without crouching or sprinting.
@export var base_speed : float = 6.0
## The speed that the character moves at when sprinting.
@export var sprint_speed : float = 12.0

@export var crouch_speed : float = 1.0
@export var slide_speed : float = 15.0
#acceleration is used for motion smoothing
@export var acceleration : float = 10.0
@export var jump_velocity : float = 4.5
@export var weight : float = 0.5

@export var max_slide_friction: float = 0.4
@export var time_to_max_slide_friction: float = 6.0
@export var slide_min_speed: float = 2.0
var slide_time_factor: float = 1.0 / slide_min_speed
var slide_velocity: Vector3 = Vector3.ZERO
var slide_friction: float = 0
var slide_time: float = 0.0

@export var max_speed_limit: float = 9999.0 #SPEEEEEEDDDDD (change this to change bhop speed) CHANGE THIS TO CHANGE BHOP SPEED THIS IS ALSO LIKE THE GLOBAL SPEED CAP SO CHANGE THIS TO CHANGE MAX SPRINT SPEED TOO
@export var mouse_sensitivity : float = 0.1

@export var air_acceleration : float = 30
@export var air_max_speed : float = 6.0

@export var immobile : bool = false
#endregion

#region BODY NODES

@export_group("Nodes")

@export var HEAD : Node3D
@export var CAMERA : Camera3D
@export var HEADBOB_ANIMATION : AnimationPlayer
@export var JUMP_ANIMATION : AnimationPlayer
@export var CROUCH_ANIMATION : AnimationPlayer
@export var COLLISION_MESH : CollisionShape3D
@export var HAND : AnimatedSprite3D

#endregion

#region ORPHAN INFORMATION
var can_deposite = false
@export var throw_force : float = 5.0
@export var throw_upward : float = 3.0

signal money_changed(amount: int, final: int, item_sold: String)
var money = 0
var extracted_orphans = 0
var max_orphans = 1
var current_orphans = 0
var can_grab = false

#the actual node we want to grab (so we can instantiate it)
var interactable : Node3D
#the index of the node we grabbed (so we can find the scene to instantiate
#we can't immediately set it to held item index b/c we don't actually know if we picked up the 
#node above or not, it's just what the area 2D detected
var held_item_index : String
#duh
var holding = false
#tells the player if they can throw it or not
@export var POPUP : Label

@export var max_items := 3
var inventory : Array[String] = []
var selected := 0
var nearby_items : Array[Item] = []
#endregion

#region Feature Settings Export Group

@export_group("Feature Settings")
@export var jumping_enabled : bool = true
@export var motion_smoothing : bool = true
@export var sprint_enabled : bool = true
@export var crouch_enabled : bool = true
@export var dynamic_fov : bool = true
@export var view_bobbing : bool = true
@export var jump_animation : bool = true
@export var pausing_enabled : bool = true
@export var gravity_enabled : bool = true

#endregion

#region Member Variable Initialization

# These are variables used in this script that don't need to be exposed in the editor.
var speed : float = base_speed
var current_speed : float = 0.0
# States: normal, crouching, sprinting
var state : String = "normal"
var low_ceiling : bool = false # This is for when the ceiling is too low and the player needs to crouch.
var was_on_floor : bool = true # Was the player on the floor last frame (for landing animation)



# Get the gravity from the project settings to be synced with RigidBody nodes
var gravity = 18
# Stores mouse input for rotating the camera in the physics process
var mouseInput : Vector2 = Vector2(0,0)

#endregion

#region SFX Sounds
@export_group("SFX")

@export var step1 : AudioStreamMP3
@export var step2 : AudioStreamMP3
#endregion

#region Main Control Flow
func _ready():
	#It is safe to comment this line if your game doesn't start with the mouse captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# If the controller is rotated in a certain direction for game design purposes, redirect this rotation into the head.
	HEAD.rotation.y = rotation.y
	rotation.y = 0
	initialize_animations()
	enter_normal_state()
	current_stamina=max_stamina

func _physics_process(delta): # Most things happen here.
	HEAD.rotation_degrees.x = clampf(HEAD.rotation_degrees.x, -89.0, 89.0)
	handle_grab()
	handle_throw()
	
	# Sliding
	if state == "sliding":
		slide_time += delta * slide_time_factor
		slide_friction = lerp(0.0, max_slide_friction, min(slide_time, 1.0))
		print(slide_time , " | " , slide_friction)
	
	# Gravity
	
	if Input.is_action_just_pressed("use_item") and holding:
		use_item()
	
	handle_jumping()

	var input_dir = Vector2.ZERO

	input_dir = Input.get_vector("left", "right", "forward", "backward")
		
	handle_movement(delta, input_dir)
	
	if not is_on_floor():
		if velocity.y > 0:
			velocity.y -= gravity * delta
		else:
			velocity.y -= gravity * 1.5 * delta
	else:
		velocity.y = 0.0
	
	handle_head_rotation()
	
	low_ceiling = $CrouchCeilingDetection.is_colliding()
	
	handle_state(input_dir)
	handle_stamina(delta)
	
	if dynamic_fov: # This may be changed to an AnimationPlayer
		update_camera_fov()

	if view_bobbing:
		play_headbob_animation(input_dir)

	if jump_animation:
		play_jump_animation()

	was_on_floor = is_on_floor() # This must always be at the end of physics_process

#endregion


#region Input Handling

func _input(event):
	if event.is_action_pressed("next_item") and not inventory.is_empty():
		selected = wrapi(selected + 1, 0, inventory.size())
		print("holding: ", inventory[selected])

func handle_throw():
	if Input.is_action_just_pressed("throw") and holding:
		release_item(throw_force)
		HAND.play("throwing")
	elif Input.is_action_just_pressed("drop"):
		release_item(0.0)
	
func handle_grab():
	interact_changed.emit(false)
	if not Input.is_action_just_pressed("interact"):
		return
	if not interact_ray.is_colliding():
		return
	interactable = interact_ray.get_collider()
	if not is_instance_valid(interactable):
		return
	interact_changed.emit(true)

	# doors
	if interactable.is_in_group("door"):
		interactable.interact()
		interactable = null
		return

	# car: sell the item you're holding
	if interactable.is_in_group("deposit") and holding:
		var item_name = inventory[selected]
		var temp = ItemDB.REGISTRY[item_name].instantiate()
		var item_value = temp.value
		temp.free()  # only needed it to read the value
		money += item_value
		money_changed.emit(item_value, money, item_name)
		remove_selected()
		interactable = null
		return

	# pick up an item into the inventory
	if interactable is Item:
		if inventory.size() >= max_items:
			print("inventory full!")
			return
		var item_name = interactable.pick_up()
		inventory.append(item_name)
		selected = inventory.size() - 1
		holding = true
		HAND.play(item_name)
		interactable = null

# removes the selected item from the inventory and fixes up the hand
func remove_selected():
	inventory.remove_at(selected)
	selected = clampi(selected, 0, max(inventory.size() - 1, 0))
	holding = not inventory.is_empty()
	HAND.play(inventory[selected] if holding else "idle")

func release_item(launch_speed: float):
	if inventory.is_empty():
		return
	var item_name = inventory[selected]
	remove_selected()
	
	var dir = -HEAD.global_transform.basis.z
	var item = ItemDB.spawn(item_name, HEAD.global_position+ dir*2.0)
	if item == null:
		return
	if launch_speed > 0:
		item.velocity = dir*launch_speed + Vector3.UP*throw_upward + velocity
	else:
		item.velocity = Vector3.ZERO
	
		
func handle_jumping():
	if jumping_enabled:
		if Input.is_action_just_pressed("jump") and is_on_floor() and not low_ceiling:
			if jump_animation:
				JUMP_ANIMATION.play("jump", 0.25)
			
			velocity.y = jump_velocity
			
			if state == "sliding":
				print("im out 1.3 seconds")
				print(slide_velocity , " | " , velocity)
				velocity *= Vector3(5, 1, 5)
				print(slide_velocity , " | " , velocity)

func handle_movement(delta, input_dir):
	var direction = Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, HEAD.rotation.y)
	var horizontal = Vector3(velocity.x, 0, velocity.z) - knockback_velocity
		
	#normal grounded movement
	
	if state == "sliding":
		slide_velocity = slide_velocity.move_toward(Vector3.ZERO, slide_friction * slide_time)
		horizontal = slide_velocity
	
	elif is_on_floor():
		var target = direction * speed
		var time = 1.0 - exp(-acceleration * delta)
		horizontal = horizontal.lerp(target, time)

	#air momentum (will probably need tweaking)
	else:
		if direction:
			var along = horizontal.dot(direction)
			var add = clampf(air_max_speed - along, 0.0, air_acceleration * delta)
			horizontal += direction * add
	
	knockback_velocity = knockback_velocity.move_toward(Vector3.ZERO, knockback_decay * delta)
	
	var final_horizontal = Vector3(horizontal.x + knockback_velocity.x, 0, horizontal.z + knockback_velocity.z)
	
	if final_horizontal.length() > max_speed_limit:
		final_horizontal = final_horizontal.normalized() * max_speed_limit
	
	velocity.x = horizontal.x + knockback_velocity.x
	velocity.z = horizontal.z + knockback_velocity.z
	
	move_and_slide()
	
	
func handle_head_rotation():
	HEAD.rotation_degrees.y -= mouseInput.x * mouse_sensitivity
	HEAD.rotation_degrees.x -= mouseInput.y * mouse_sensitivity
		
	mouseInput = Vector2(0,0)


#endregion

#region State Handling
func handle_state(moving):
	# Crouching / Fail Sprint
	if state == "sliding":
		if not Input.is_action_pressed("slide") or not is_on_floor() or slide_velocity.length() < slide_min_speed:
			if low_ceiling:
				enter_crouch_state()
			else:
				enter_normal_state()
		return
		
	if state == "crouching":
		if not Input.is_action_pressed("slide") and not low_ceiling:
			enter_normal_state()
	else:
		if Input.is_action_just_pressed("slide"):
			if Vector3(velocity.x, 0, velocity.y).length() > 1.0 and is_on_floor():
				enter_slide_state()
				return
			else:
				enter_crouch_state()
				return
	
	if sprint_enabled and state != "crouching":
		var wants_sprint =  Input.is_action_pressed("sprint") and moving.length() > 0.1
		if wants_sprint and state != "sprinting":
			if not exhausted and current_stamina>min_stamina_to_sprint:
				enter_sprint_state()
		elif not wants_sprint and state == "sprinting":
			enter_normal_state()

# Any enter state function should only be called once when you want to enter that state, not every frame.
func enter_normal_state():
	print("entering normal state")
	var prev_state = state
	if prev_state == "crouching" or prev_state == "sliding":
		CROUCH_ANIMATION.play_backwards("crouch")
		CROUCH_ANIMATION.play("RESET")
	state = "normal"
	speed = base_speed

func enter_crouch_state():
	print("entering crouch state")
	state = "crouching"
	speed = crouch_speed
	CROUCH_ANIMATION.play("crouch")

func enter_slide_state():
	print("entering slide state")
	
	state = "sliding"
	
	var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)
	var slide_direction : Vector3
	
	# Get the direction the plaer is trying to slide in
	if horizontal_velocity.length() > 0.1:
		slide_direction = horizontal_velocity.normalized()
	else:
		slide_direction = -HEAD.global_transform.basis.z
		slide_direction.y = 0
		slide_direction = slide_direction.normalized()
	
	var current_slide_speed = clamp(max(horizontal_velocity.length(), slide_speed), slide_speed, max_speed_limit)
	# Reset the lerp of slide friction towards the max so you can't slide forever ! (change to a curve at some point!!)
	slide_friction = 0.0
	slide_time = 0.0
	
	slide_velocity = slide_direction * current_slide_speed
	CROUCH_ANIMATION.play("crouch")
	
func enter_sprint_state():
	print("entering sprint state")
	var prev_state = state
	if prev_state == "crouching":
		CROUCH_ANIMATION.play_backwards("crouch")
	state = "sprinting"
	speed = sprint_speed
	
func handle_stamina(delta: float) -> void:
	var before= current_stamina
	if state=="sprinting":
		current_stamina -= stamina_drain*delta
		regen_timer=regen_delay
		if current_stamina<=0.0:
			current_stamina=0.0
			exhausted = true
			enter_normal_state()
	else:
		if regen_timer>0.0:
			regen_timer -= delta
		else:
			current_stamina=min(current_stamina+stamina_regen*delta, max_stamina)
		if exhausted and current_stamina>=stamina_recover_threshold:
			exhausted = false
	if not is_equal_approx(before, current_stamina):
		stamina_changed.emit(current_stamina, max_stamina)

#endregion

#region Animation Handling

func initialize_animations():
	# Reset the camera position
	# If you want to change the default head height, change these animations.
	HEADBOB_ANIMATION.play("RESET")
	JUMP_ANIMATION.play("RESET")
	CROUCH_ANIMATION.play("RESET")
	HAND.play("idle")

func play_headbob_animation(moving):
	if moving and is_on_floor():
		var use_headbob_animation = "walk"
		var was_playing : bool = false
		if HEADBOB_ANIMATION.current_animation == use_headbob_animation:
			was_playing = true

		HEADBOB_ANIMATION.play(use_headbob_animation, 0.25, 2.0)
		HEADBOB_ANIMATION.speed_scale = (speed / base_speed)
		
		if !was_playing:
			HEADBOB_ANIMATION.seek(float(randi() % 2)) # Randomize the initial headbob direction
			# Let me explain that piece of code because it looks like it does the opposite of what it actually does.
			# The headbob animation has two starting positions. One is at 0 and the other is at 1.
			# randi() % 2 returns either 0 or 1, and so the animation randomly starts at one of the starting positions.
			# This code is extremely performant but it makes no sense.

	else:
		if HEADBOB_ANIMATION.current_animation == "sprint" or HEADBOB_ANIMATION.current_animation == "walk":
			HEADBOB_ANIMATION.speed_scale = 1
			HEADBOB_ANIMATION.play("RESET", 1)

func play_jump_animation():
	if !was_on_floor and is_on_floor(): # The player just landed
		var facing_direction : Vector3 = CAMERA.get_global_transform().basis.x
		var facing_direction_2D : Vector2 = Vector2(facing_direction.x, facing_direction.z).normalized()
		var velocity_2D : Vector2 = Vector2(velocity.x, velocity.z).normalized()
		$sound_player/jump.play()
		# Compares velocity direction against the camera direction (via dot product) to determine which landing animation to play.
		var side_landed : int = round(velocity_2D.dot(facing_direction_2D))
#
		#if side_landed > 0:
			#JUMP_ANIMATION.play("land_right", 0.25)
		#elif side_landed < 0:
			#JUMP_ANIMATION.play("land_left", 0.25)
		#else:
			#JUMP_ANIMATION.play("land_center", 0.25)

#endregion

#region Health

#applies knockback to the player. parameters:
#source - node that applies knockback
#push - amount to launch sideways
#launch - amount to launch upwards

func apply_knockback(source: Node3D, push : int, launch: int):
	
	var direction = global_position - source.global_position
	direction.y = 0.0
	if direction.length() < 0.01:
		direction = Vector3.BACK
	direction = direction.normalized()
	
	
	#currently you can kinda break out of knockback if its too weak so idk how we want to do this
	knockback_velocity = direction * push
	velocity.x = knockback_velocity.x
	velocity.z = knockback_velocity.z
	slide_velocity = Vector3.ZERO
	if launch > 0.0:
		print("applying knockback")
		velocity.y = launch

func take_damage(damage: float):
	print("taking damage!")
	current_health = max(current_health - int(damage), 0)
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		die()

func heal(amount:float):
	if current_health<=0:
		return
	current_health=min(current_health+int(amount), 100)
	health_changed.emit(current_health, max_health)

#trigger all the negative parts of suspicion, reset suspicion meter
func penalize():
	current_suspicion = 0

func increase_suspicion(penalty: int):
	current_suspicion += penalty
	print("sus")
	sus_changed.emit(current_suspicion, max_suspicion)
	print("emitted signal")
	if current_suspicion >= max_suspicion:
		penalize()


func die():
	print("dead")
#endregion

#region Misc Functions

func update_camera_fov():
	if state == "sprinting":
		CAMERA.fov = lerp(CAMERA.fov, 90.0, 0.3)
	elif state == "sliding":
		CAMERA.fov = lerp(CAMERA.fov, 110.0, 0.3)
	else:
		CAMERA.fov = lerp(CAMERA.fov, 80.0, 0.3)

#endregion

#region Orphan Grabbing
func _on_grab_body_entered(body: Node3D) -> void:
	if (body is Item):
		nearby_items.append(body)
		POPUP.set_text("Press E to pick up " + body.item_name)


func _on_grab_body_exited(body: Node3D) -> void:
	nearby_items.erase(body)
	if nearby_items.is_empty():
		POPUP.set_text("")

<<<<<<< Updated upstream
=======
func handle_throw():
	if Input.is_action_just_pressed("throw") and holding:
		HAND.play("throwing")
		#get the item packed scene
		var item = ITEM_REGISTRY.get(held_item_index).instantiate()
		
		#find where the camera is pointing and add the child to the SCENE (not the actual node)
		var dir = -HEAD.global_transform.basis.z
		get_tree().current_scene.add_child(item)
		#push it's original position from the player to be about 2m away
		item.global_position = HEAD.global_position + (-HEAD.global_transform.basis.z * 2.0)
		#set it's launch velocity with a stronger upwards force
		var launch = dir * throw_force + Vector3.UP * throw_upward + velocity
		item.velocity = launch
		
		#reset animations and variables
		held_item_index = ""
		HAND.play("idle")
		current_orphans -= 1
		holding = false
		
		
#the crosshair is supposed to change but im too tired to implement rn lol
func handle_grab():
	#signal (idk why this is hear but it works so whatever
	interact_changed.emit(false)
	
	#quit out early if the ray doesn't exist or we didn't press the el button
	if not Input.is_action_just_pressed("interact"):
		return
	if not interact_ray.is_colliding():
		return
	#interactable should now be set to a node that we found
	#we know we have one because we quit out before if we didn't see a ray
	interactable = interact_ray.get_collider()
	if not is_instance_valid(interactable):
		return
	interact_changed.emit(true)
	
	#stop here if we hit a door, because doors have different interact properties
	#than normal pickupable items
	if interactable.is_in_group("door"):
		print("trying to open de dore")
		interactable.interact()
		interactable = null
		return 
	print("found an object not a door")
	
	
	#if we're holding sm then we're gonna deposit the item
	if interactable.is_in_group("deposit") and holding:
		print("attempting to deposit")
		var item = ITEM_REGISTRY.get(held_item_index).instantiate()
		money += item.value
		money_changed.emit(item.value, money, held_item_index)
		held_item_index = ""
		HAND.play("idle")
		current_orphans -=1
		holding = false
		return
	
	
	#if we're not holding anything, then we're good to grab the item
	if not holding:
		#held_item_index is the name of the item
		held_item_index = interactable.fucking_die()
		holding = true
		#animations for the hand are already named the exact same as the 
		#actual item so we can just reuse the string (pretty cool right)
		HAND.play(held_item_index)
		return


func use_item():
	if (interactable.is_in_group("item")):
		holding = false
		#the use() function takes in the player as a parameter
		#this is because it needs to call methods on the player but it has no
		#way of accessing the player's methods so we ned to pass it in
		interactable.use(self)
		HAND.play("idle")
		#interactable is set to null wheever we pass something in
		interactable = null
>>>>>>> Stashed changes
#endregion
