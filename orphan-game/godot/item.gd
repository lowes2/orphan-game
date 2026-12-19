class_name Item
extends CharacterBody3D

@export var item_name : String = ""
@export var cakedness = .6
@export var wall_cakedness = 0.5
@export var gravity = 18
@export var air_drag = 1
#friction (i got tired man ok)
@export var frick_deez_nuts = 15.0
@export var stop_speed = 1.5
var value = 0
var heal = 0
var damage = 0
#determines if the item can be sold or not
#equipment is never sellable (like deposited at the car)
var sellable = true
#will change to equipment if the item is an equipment (duh)
var type = "item"


@export var icon : Texture2D


#really important: use _init inside of the actual item
#this is because we typically don't add the child as a node, but we DO 
#instantiate it
#ready() runs when the node is added, not when it's intialized.
func _ready():
	add_to_group("item")

func pick_up() -> String: 
	queue_free()
	return item_name

##IMPORTANT: ALL ITEM NODES MUST HAVE ANIMATED SPRITE3D AS THEIR FIRST CHILD
func get_icon():
	return get_child(0).sprite_frames.get_frame_texture("default", 0)
	

func use(_player: Node3D):
	pass

func handle_bounce(delta: float):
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




#this code is repeated for every single interactable item
func _physics_process(delta: float):
	handle_bounce(delta)
