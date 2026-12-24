extends CanvasLayer

var grandma
var current : Building = null
var current_tray: Tray = null
var station := ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grandma = get_tree().get_first_node_in_group("grandma")
	grandma.money_changed.connect(_on_money_changed)
	$MoneyLabel.text = "$%d" % grandma.money
	var m = $BuildingMenu/VBoxContainer
	m.get_node("Work").pressed.connect(func(): current.interact(grandma); close_menu())
	m.get_node("Collect").pressed.connect(func(): grandma.collect_from(current, int(m.get_node("CollectAmount").value)); close_menu())
	m.get_node("Upgrade").pressed.connect(func(): current.upgrade(grandma); open_menu(current))
	m.get_node("Assign").pressed.connect(func(): grandma.assign_to(current); open_menu(current))
	m.get_node("Unassign").pressed.connect(func(): grandma.unassign_from(current); open_menu(current))
	m.get_node("Close").pressed.connect(close_menu)
	
	var d = $DeskPanel/VBoxContainer
	d.get_node("Sign").pressed.connect(_on_sign)
	d.get_node("Send").pressed.connect(_on_send)
	d.get_node("Close").pressed.connect(func(): $DeskPanel.visible = false; grandma.can_move = true)
	
	var tm = $TrayMenu/VBoxContainer
	tm.get_node("Assign").pressed.connect(func(): grandma.assign_to(current_tray); open_tray_menu(current_tray))
	tm.get_node("Unassign").pressed.connect(func(): grandma.unassign_from(current_tray); open_tray_menu(current_tray))
	tm.get_node("Close").pressed.connect(func(): $TrayMenu.visible = false; grandma.can_move = true)
	
	tm.get_node("Eat").pressed.connect(func():
		if current_tray.take(1) == 1:
			GameState.health = min(GameState.health+10, 100)
		open_tray_menu(current_tray))
	tm.get_node("Pack").pressed.connect(func():
		if current_tray.take(1) ==1:
			GameState.packed_food +=1 
		open_tray_menu(current_tray))

func open_tray_menu(t: Tray):
	current_tray = t
	grandma.can_move = false
	var tm = $TrayMenu/VBoxContainer
	tm.get_node("Assign").text = "Assign orphan (%d free)" %GameState.orphans
	tm.get_node("Assign").disabled = GameState.orphans == 0
	tm.get_node("Unassign").text = "Remove orphan (%d here)" % t.orphans
	tm.get_node("Unassign").disabled = t.orphans == 0
	$TrayMenu.visible = true
	tm.get_node("Eat").text = "Eat 1 (+10 HP, now %d)" % GameState.health
	tm.get_node("Eat").disabled = t.stock == 0 or GameState.health >= 100
	tm.get_node("Pack").text = "Pack for tonight (%d packed)" % GameState.packed_food
	tm.get_node("Pack").disabled = t.stock == 0

func open_desk():
	grandma.can_move = false
	var d  = $DeskPanel/VBoxContainer
	d.get_node("Info").text = "Mortage left: $%d\nYou have: $%d" %[GameState.mortage_left, GameState.money]
	d.get_node("Amount").text = ""
	d.get_node("Amount").editable=true
	d.get_node("Send").disabled = true
	$DeskPanel.visible = true
	
func _on_sign():
	var txt = $DeskPanel/VBoxContainer/Amount.text
	if not txt.is_valid_int() or txt.to_int()<=0:
		return
	$DeskPanel/VBoxContainer/Amount.editable=false
	$DeskPanel/VBoxContainer/Send.disabled = false
	
func _on_send():
	var amt = int($DeskPanel/VBoxContainer/Amount.text)
	amt = min(amt, GameState.money, GameState.mortage_left)
	GameState.money-=amt
	GameState.mortage_left -= amt
	grandma.money_changed.emit(-amt, GameState.money, "mortage")
	if GameState.mortage_left<= 0:
		GameState.win()
	open_desk()
	
func open_menu(b: Building):
	current = b
	grandma.can_move = false
	var m = $BuildingMenu/VBoxContainer
	var wrong_product = grandma.carried_amount > 0 and grandma.carried_product != b.product_name
	m.get_node("Collect").disabled = b.stock == 0 or wrong_product
	m.get_node("CollectAmount").max_value = max(b.stock, 1)
	m.get_node("CollectAmount").value = b.stock
	m.get_node("CollectAmount").editable = b.stock > 0 and not wrong_product
	m.get_node("Unassign").text = "Remove orphan (%d here)" % b.orphans
	m.get_node("Unassign").disabled = b.orphans == 0
	m.get_node("Upgrade").text = "Upgrade ($%d)" % b.upgrade_cost
	m.get_node("Upgrade").disabled = GameState.money < b.upgrade_cost
	m.get_node("Assign").text = "Assign orphan (%d left)" % GameState.orphans
	m.get_node("Assign").disabled = GameState.orphans == 0
	$BuildingMenu.visible = true
	
func close_menu():
	$BuildingMenu.visible = false
	grandma.can_move = true
	
func _on_money_changed(amount: int, total:int, reason: String):
	$MoneyLabel.text = "$%d" % total
	var tween = create_tween()
	$MoneyLabel.modulate = Color.GREEN if amount > 0 else Color.RED
	tween.tween_property($MoneyLabel, "modulate", Color.WHITE, .5)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#var bakery = get_parent()
	#var secs = int(get_parent().time_left)
	#$TimeLabel.text = "Day %d %d:%02d" % [GameState.day, secs/60, secs%60]
	var t = grandma.get_nearest_target()
	if t == null:
		$Prompt.text = ""
	elif t is Building:
		$Prompt.text = "E: open menu"
	elif t is Tray:
		if grandma.carried_amount > 0:
			$Prompt.text = "E: stock tray (%d/%d)" % [t.stock, t.capacity]
		else:
			$Prompt.text = "E: tray menu"
	elif t.is_in_group("bed"):
		$Prompt.text = "E: sleep (start night)"
	elif t.is_in_group("desk"):
		$Prompt.text = "E: pay mortage ($%d left)" % GameState.mortage_left
	elif t.is_in_group("stairs"):
		$Prompt.text = "E: take stairs"
	elif t.is_in_group("station"):
		$Prompt.text = "E: use %s" %t.kind
		
func open_station(kind):
	station = kind
	grandma.can_move = false
	var list = $StationPanel/List
	for child in list.get_children():
		child.queue_free()
	
	if kind == "library":
		for u in GameState.UPGRADES:
			var owned = GameState.has_upgrade(u.id)
			var locked = u.needs != "" and not GameState.has_upgrade(u.needs)
			var b = add_button(list, ("✔" if owned else "") + "%s $%d" % [u.name, u.cost])
			b.disabled = owned or locked or GameState.money < u.cost
			b.pressed.connect(func(): buy_upgrade(u))
	elif kind == "computer":
		add_label(list, "Equipment: %s (%d/2)" % [", ".join(GameState.equipment), GameState.equipment.size()])
		for item in GameState.SHOP:
			var cost = GameState.SHOP[item]
			var b = add_button(list, "Buy %s $%d" % [item, cost])
			b.disabled = GameState.equipment.size() >= 2 or GameState.money < cost
			b.pressed.connect(func(): buy_item(item, cost))
		var t = GameState.knuckle_tier
		if t < 3:
			var kcost = GameState.KNUCKLE_COSTS[t + 1]
			var kb = add_button(list, "Upgrade knuckles: %s -> %s $%d" % [GameState.KNUCKLE_NAMES[t], GameState.KNUCKLE_NAMES[t+1], kcost])
			kb.disabled = GameState.money < kcost
			kb.pressed.connect(func(): pay(kcost); GameState.knuckle_tier += 1; open_station("computer"))
		else:
			add_label(list, "Knuckles: Gold (max)")
	elif kind == "crystal":
		if GameState.next_modifier == "":
			add_label(list, "The ball is clear. Tonight is safe.")
		else:
			add_label(list, "Tonight: %s" % GameState.next_modifier)
			var b = add_button(list, "Banish it $100")
			b.disabled = GameState.money < 100
			b.pressed.connect(func(): pay(100); GameState.next_modifier = ""; open_station("crystal"))
			
	var close = add_button(list, "Close")
	close.pressed.connect(func(): $StationPanel.visible = false; grandma.can_move = true)
	$StationPanel.visible = true
	
		

func add_button(parent, text) -> Button:
	var b = Button.new()
	b.text = text
	parent.add_child(b)
	return b

func add_label(parent, text):
	var l = Label.new()
	l.text = text
	parent.add_child(l)

func pay(cost):
	GameState.money -= cost
	grandma.money_changed.emit(-cost, GameState.money, "shop")

func buy_upgrade(u):
	pay(u.cost)
	GameState.owned.append(u.id)
	open_station("library")

func buy_item(item, cost):
	pay(cost)
	GameState.equipment.append(item)
	open_station("computer")
