extends CharacterBody2D

@export var speed := 200.0
@export var refill_time := 3.0
var orphans := 0
var refill_progress := 0.0

var money:
	get: return GameState.money
	set(value): GameState.money = value
var carried_product := ""
var carried_amount := 0
var can_move := true
signal money_changed(amount: int, total: int, reason: String)

func _physics_process(_delta):
	if not can_move: return
	var dir = Input.get_vector("left", "right", "forward", "backward")
	var mult = 1.35 if GameState.has_upgrade("bone_lube") else 1.0
	velocity = dir*speed*mult
	move_and_slide()
	
	if Input.is_action_just_pressed("interact"):
		var t = get_nearest_target()
		if t: handle_interact(t)
			
func collect_from(b, amount: int):
	# can't mix products in your hands
	if carried_amount > 0 and carried_product != b.product_name:
		return
	var n = min(amount, b.stock)
	carried_product = b.product_name
	carried_amount += n
	b.stock -= n

func assign_to(b):
	if GameState.orphans > 0:
		b.orphans += 1
		GameState.orphans -= 1
		
func unassign_from(t):
	if t.orphans>0:
		t.orphans-=1
		GameState.orphans+=1
		
func handle_interact(t):
	if t.is_in_group("building"):
		get_tree().get_first_node_in_group("hud").open_menu(t)
		return
		
		#if t.stock>0 and carried_amount == 0:
			#carried_product = t.product_name
			#carried_amount = t.stock
			#t.stock = 0
			#print("carrying ", carried_amount, " ", carried_product)
		#else:
			#t.interact(self)
		#return
	if t.is_in_group("tray") and carried_amount > 0:
		if t.product_name != carried_product:
			print("wrong tray")
			return
		var placed = t.add(carried_amount)
		carried_amount -= placed
		if carried_amount == 0:
			carried_product = ""
		print("placed ", placed, ", still carrying ", carried_amount)
		return
	if t.is_in_group("bed"):
		GameState.start_night()
		return
	if t.is_in_group("desk"):
		get_tree().get_first_node_in_group("hud").open_desk()
		return
	if t.is_in_group("tray"):
		get_tree().get_first_node_in_group("hud").open_tray_menu(t)
		return
	if t.is_in_group("stairs"):
		global_position = t.target.global_position
		return
	if t.is_in_group("station"):
		get_tree().get_first_node_in_group("hud").open_station(t.kind)
		return

func get_nearest_target():
	var bodies = $Reach.get_overlapping_bodies()
	bodies.erase(self)
	if bodies.is_empty():
		return null
	bodies.sort_custom(func(a, b): return global_position.distance_to(a.global_position) < global_position.distance_to(b.global_position))
	return bodies[0]
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
