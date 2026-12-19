extends CharacterBody2D

@export var speed := 200.0
var money:
	get: return GameState.money
	set(value): GameState.money = value
var carried_product := ""
var carried_amount := 0
signal money_changed(amount: int, total: int, reason: String)

func _physics_process(_delta):
	var dir = Input.get_vector("left", "right", "forward", "backward")
	velocity = dir*speed
	move_and_slide()
	
	if Input.is_action_just_pressed("interact"):
		var t = get_nearest_target()
		if t: handle_interact(t)
	if Input.is_action_just_pressed("upgrade"):
		var t = get_nearest_target()
		if t is Building: t.upgrade(self)
	if Input.is_action_just_pressed("assign"):
		var t = get_nearest_target()
		if t is Building and GameState.orphans >0:
			t.orphans += 1
			GameState.orphans -= 1
		
func handle_interact(t):
	if t.is_in_group("building"):
		if t.stock>0 and carried_amount == 0:
			carried_product = t.product_name
			carried_amount = t.stock
			t.stock = 0
			print("carrying ", carried_amount, " ", carried_product)
		else:
			t.interact(self)
		return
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
		get_tree().change_scene_to_file("res://tscn/world.tscn")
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
