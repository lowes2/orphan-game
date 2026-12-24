extends Node3D


@export var PLAYER : Node3D
@export var throw_force : float = 5.0
@export var throw_upward : float = 3.0
@export var interact_ray : RayCast3D
@export var HAND : AnimatedSprite3D
#when the player's grab collider is touching something
#to_grab is set to this
var to_grab : Node3D
#it will store all of the player's items
#by default, if there is no item then use "idle".
var inventory : Array[String] = ["idle","idle","idle"]

signal slot_changed(slot : int, item_name : String)
#ranges from 0 to inventory length (currently max of 3)
var selected = 0
var holding = false
var max_items = 3

signal interact_changed()
signal money_changed(amount: int, final: int, item_sold: String)

func _ready():
	# bring the equipment bought at the Computer into the purse
	var gear = GameState.equipment.duplicate()
	if GameState.next_modifier == "Uphill Walk":
		gear = gear.slice(0, 1)          # doc: only the first item
	for i in gear.size():
		inventory[i] = gear[i]
	GameState.equipment.clear()
	holding = inventory[selected] != "idle"
	# wait one frame so the HUD has connected to slot_changed first
	call_deferred("refresh_slots")

func refresh_slots():
	for i in inventory.size():
		slot_changed.emit(i, inventory[i])
	update_hand()

func _process(_delta: float):
	handle_grab()
	handle_throw()

func _input(event):
	if event.is_action_pressed("next_item") and not inventory.is_empty():
		selected = wrapi(selected + 1, 0, inventory.size())
		print("holding: ", inventory[selected])
		update_hand()
	#is there an easier way to do ts
	if event.is_action_pressed("item 1"):
		print("switching to item 1")
		selected = 0
		update_hand()
	elif event.is_action_pressed("item 2"):
		print("switching to item 2")
		selected = 1
		update_hand()
	elif event.is_action_pressed("item 3"):
		print("switching to item 3")
		selected = 2
		update_hand()
	

func update_hand():
	slot_changed.emit(selected, inventory[selected])
	PLAYER.HAND.play(inventory[selected])
		

func handle_throw():
	if Input.is_action_just_pressed("throw") and holding:
		release_item(throw_force)
		print("dropping item")
		PLAYER.HAND.play("throwing")
	elif Input.is_action_just_pressed("drop"):
		release_item(0.0)
	
func handle_grab():
	interact_changed.emit(false)
	if not Input.is_action_just_pressed("interact"):
		return
	if not interact_ray.is_colliding():
		return
	to_grab = interact_ray.get_collider()
	if not is_instance_valid(to_grab):
		print(" 2junk")
		return
	interact_changed.emit(true)

	# doors
	if to_grab.is_in_group("door"):
		to_grab.interact()
		to_grab = null
		return
	
	print("junk")
	
	##i haven't put this code back because idk how it works and i dont want anything to break
	##also allison the bakery game part uses a diff player and diff world in 2D space
	#if to_grab.is_in_group("building"):
		#if to_grab.stock>0 and carried_amount == 0:
			#carried_product = to_grab.product_name
			#carried_amount = to_grab.stock
			#to_grab.stock = 0
			#print("carrying ", carried_amount, " ", carried_product)
		#else:
			#to_grab.interact(self)
		#to_grab = null
		#return
	
	#if to_grab.is_in_group("tray") and carried_amount> 0:
		#if to_grab.product_name != carried_product:
			#print("wrong tray")
			#return
		#var placed = to_grab.add(carried_amount)
		#carried_amount -= placed
		#if carried_amount == 0:
			#carried_product = ""
		#print("placed ", placed, ", still carrying ", carried_amount)
		#to_grab = null
		#return

	# car: sell the item you're holding
	if to_grab.is_in_group("deposit") and holding:
		
		#idek bro
		var temp = ItemDB.REGISTRY[inventory[selected]].instantiate()
		inventory[selected] == "idle"
		var item_value = temp.value
		temp.free()  # only needed it to read the value
		PLAYER.money += item_value
		money_changed.emit(item_value, PLAYER.money, inventory[selected])
		
		if inventory[selected] == "orphan":
			GameState.orphans +=1
		
		remove_selected()
		to_grab = null
		holding = true
		return

	# pick up an item into the inventory
	if to_grab is Item:
		#get the spot in the inventory we want
		#if it doens't exist, we can't pick up any more items
		var loc = inventory.find("idle")
		print("picking up junk")
		if loc == -1:
			print("inventory full!")
			return
		var item_name = to_grab.pick_up()
		#inventory.find finds the next available slot but we would rather prefer the slot 
		#we have selected
		if inventory[selected] != "idle":
			selected = loc
		inventory.set(selected, item_name)
		PLAYER.HAND.play(item_name)
		to_grab = null
		holding = true
	update_hand()

## removes the selected item from the inventory and fixes up the hand
func remove_selected():
	inventory.set(selected, "idle")
	#holding = not inventory.is_empty()
	holding = inventory.find("idle") != -1
	PLAYER.HAND.play(inventory[selected] if holding else "idle")
	update_hand()

func release_item(launch_speed: float):
	var item_name = inventory[selected]
	remove_selected()
	print("trying to throw")
	var dir = -PLAYER.HEAD.global_transform.basis.z
	var item = ItemDB.spawn(item_name, PLAYER.HEAD.global_position+ dir*2.0)
	if item == null:
		return
	if launch_speed > 0:
		item.velocity = dir*launch_speed + Vector3.UP*throw_upward + PLAYER.velocity
	else:
		item.velocity = Vector3.ZERO




func use_item():
	#cancel function if we aren't holding anything or the item we want to use is blacklisted
	if not holding or ItemDB.is_blacklisted(inventory[selected]):
		print("item was blacklisted")
		return
	#instantiate the selected item so we can access it's values
	#if it's an orphan, then we should immediately return
	var temp = ItemDB.REGISTRY[inventory[selected]].instantiate()
	if temp.item_name == "orphan":
		return
	
	if not temp.type == "equipment":
		
		print("trying to use 2")
		#set holding to true if we still have another item to hold
		holding = inventory.find("idle") != -1
		#not entirely sure how to do this but we're gonna say that every item can heal but most just heal for 0
		PLAYER.heal(temp.heal)
		print(str("healed for ", temp.heal))
		temp.free()
		PLAYER.HAND.play("idle")
			#interactable is set to null wheever we pass something in
		remove_selected()
		return
	
	print("trying to use")
	#find the trap we want to disarm
	if not interact_ray.is_colliding():
		
		return
	to_grab = interact_ray.get_collider()
	if not is_instance_valid(to_grab):
		print("failedt o disarming")
		return
	
	if temp.has_method("use_on") and temp.use_on(to_grab, PLAYER):
		temp.free()
		return

	print(to_grab)
	if to_grab is Trap:
		print("disarming")
		to_grab.disarm()
	
