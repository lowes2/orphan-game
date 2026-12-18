extends CanvasLayer

var grandma

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grandma = get_tree().get_first_node_in_group("grandma")
	grandma.money_changed.connect(_on_money_changed)
	$MoneyLabel.text = "$%d" % grandma.money

func _on_money_changed(amount: int, total:int, reason: String):
	$MoneyLabel.text = "$%d" % total
	var tween = create_tween()
	$MoneyLabel.modulate = Color.GREEN if amount > 0 else Color.RED
	tween.tween_property($MoneyLabel, "modulate", Color.WHITE, .5)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var t = grandma.get_nearest_target()
	if t == null:
		$Prompt.text = ""
	elif t is Building:
		$Prompt.text = "E: collect / work        F: upgrade ($%d) " %t.upgrade_cost
	elif t is Tray:
		$Prompt.text = "E: stock tray (%d/%d)" % [t.stock, t.capacity]
	elif t.is_in_group("bed"):
		$Prompt.text = "E: sleep (start night)"
