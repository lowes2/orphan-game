extends CanvasLayer

var grandma
var current : Building = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grandma = get_tree().get_first_node_in_group("grandma")
	grandma.money_changed.connect(_on_money_changed)
	$MoneyLabel.text = "$%d" % grandma.money
	var m = $BuildingMenu/VBoxContainer
	m.get_node("Work").pressed.connect(func(): current.interact(grandma); close_menu())
	m.get_node("Collect").pressed.connect(func(): grandma.collect_from(current); close_menu())
	m.get_node("Upgrade").pressed.connect(func(): current.upgrade(grandma); open_menu(current))
	m.get_node("Assign").pressed.connect(func(): grandma.assign_to(current); open_menu(current))
	m.get_node("Close").pressed.connect(close_menu)

func open_menu(b: Building):
	current = b
	grandma.can_move = false
	var m = $BuildingMenu/VBoxContainer
	m.get_node("Collect").disabled = b.stock == 0 or grandma.carried_amount > 0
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
		$Prompt.text = "E: stock tray (%d/%d)" % [t.stock, t.capacity]
	elif t.is_in_group("bed"):
		$Prompt.text = "E: sleep (start night)"
