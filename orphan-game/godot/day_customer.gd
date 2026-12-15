extends CharacterBody2D

@export var speed := 120.0
var wants_product := "bread" 
var wants_amount := 0
var has_amount := 0
var owed := 0
var state := "shopping"
var target : Node2D = null

func _ready():
	wants_amount = randi_range(1, 3)
	$Patience.start(randf_range(60, 120))
	$Patience.timeout.connect(func(): state = "leaving")
	
	var products = []
	for b in get_tree().get_nodes_in_group("building"):
		if b.product_name not in products:
			products.append(b.product_name)
	wants_product = products.pick_random()

func _physics_process(delta: float) -> void:
	$Label.text = "%s %d/%d" % [wants_product, has_amount, wants_amount]
	match state:
		"shopping":
			target = find_tray()
			if target and arrived(target):
				var got = target.take(wants_amount - has_amount)
				has_amount += got
				owed += got * target.price
				if has_amount >= wants_amount:
					state = "paying"
		"paying":
			target = get_tree().get_first_node_in_group("register")
			if arrived(target):
				pay()
				state = "leaving"
		"leaving":
			target = get_tree().get_first_node_in_group("door")
			if arrived(target):
				queue_free()
	walk_to(target)

func walk_to(t):
	if t == null:
		velocity = Vector2.ZERO
	else:
		velocity = global_position.direction_to(t.global_position) * speed
	move_and_slide()

func arrived(t) -> bool:
	return global_position.distance_to(t.global_position) < 80

func find_tray():
	for tray in get_tree().get_nodes_in_group("tray"):
		if tray.product_name == wants_product and tray.stock > 0:
			return tray
	return null

func pay():
	var gma = get_tree().get_first_node_in_group("grandma")
	gma.money += owed
	gma.money_changed.emit(owed, gma.money, "sale")
	print("sold for $", owed, " - total $", gma.money)
