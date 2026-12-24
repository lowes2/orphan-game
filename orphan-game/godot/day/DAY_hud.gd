extends CanvasLayer

var grandma
var current : Building = null
var current_tray: Tray = null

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

func open_tray_menu(t: Tray):
	current_tray = t
	grandma.can_move = false
	var tm = $TrayMenu/VBoxContainer
	tm.get_node("Assign").text = "Assign orphan (%d free)" %GameState.orphans
	tm.get_node("Assign").disabled = GameState.orphans == 0
	tm.get_node("Unassign").text = "Remove orphan (%d here)" % t.orphans
	tm.get_node("Unassign").disabled = t.orphans == 0
	$TrayMenu.visible = true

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
		print("ORPHANAGE PURCHASED -- you win!")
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
	
