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
var inventory : Array[String] = []
#ranges from 0 to inventory length (currently max of 3)
var selected = 0
var max_items = 3

signal interact_changed()
signal money_changed(amount: int, final: int, item_sold: String)

func _input(event):
	if event.is_action_pressed("next_item") and not inventory.is_empty():
		selected = wrapi(selected + 1, 0, inventory.size())
		print("holding: ", inventory[selected])

func handle_throw():
	if Input.is_action_just_pressed("throw") and inventory[to_grab] != null:
		#release_item(throw_force)
		HAND.play("throwing")
	elif Input.is_action_just_pressed("drop"):
		#release_item(0.0)
	
func handle_grab():
	interact_changed.emit(false)
	if not Input.is_action_just_pressed("interact"):
		return
	if not interact_ray.is_colliding():
		return
	to_grab = interact_ray.get_collider()
	if not is_instance_valid(to_grab):
		return
	interact_changed.emit(true)

	# doors
	if to_grab.is_in_group("door"):
		to_grab.interact()
		to_grab = null
		return
		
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
	if to_grab.is_in_group("deposit") and inventory[to_grab] != null:
		var temp = ItemDB.REGISTRY[inventory[selected]].instantiate()
		var item_value = temp.value
		temp.free()  # only needed it to read the value
		PLAYER.money += item_value
		PLAYER.money_changed.emit(item_value, PLAYER.money, inventory[selected])
		#remove_selected()
		to_grab = null
		return

	# pick up an item into the inventory
	if to_grab is Item:
		if inventory.size() >= max_items:
			print("inventory full!")
			return
		var item_name = to_grab.pick_up()
		inventory.append(item_name)
		selected = inventory.size() - 1
		HAND.play(item_name)
		#to_grab = null

## removes the selected item from the inventory and fixes up the hand
#func remove_selected():
	#inventory.remove_at(selected)
	#selected = clampi(selected, 0, max(inventory.size() - 1, 0))
	#holding = not inventory.is_empty()
	#HAND.play(inventory[selected] if holding else "idle")
#
#func release_item(launch_speed: float):
	#if inventory.is_empty():
		#return
	#var item_name = inventory[selected]
	#remove_selected()
	#
	#var dir = -HEAD.global_transform.basis.z
	#var item = ItemDB.spawn(item_name, HEAD.global_position+ dir*2.0)
	#if item == null:
		#return
	#if launch_speed > 0:
		#item.velocity = dir*launch_speed + Vector3.UP*throw_upward + velocity
	#else:
		#item.velocity = Vector3.ZERO
