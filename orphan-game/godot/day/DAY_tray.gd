class_name Tray
extends StaticBody2D

@export var product_name : String = "bread"
@export var capacity : int = 10
@export var price : int = 5

@export var refill_time := 3.0
var orphans := 0
var refill_progress := 0.0

var stock := 0 

func add(amount: int) -> int:
	var space = capacity - stock
	var accepted = min(amount, space)
	stock += accepted
	return accepted
	
func _process(delta) -> void:
	if orphans > 0 and stock < capacity:
		refill_progress += delta * orphans
		if refill_progress >= refill_time:
			refill_progress = 0.0
			var src = find_source()
			if src:
				src.stock -= 1
				stock += 1
	$Label.text = "%s: %d/%d  orphans: %d" % [product_name, stock, capacity, orphans]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func find_source():
	for b in get_tree().get_nodes_in_group("building"):
		if b.product_name == product_name and b.stock > 0:
			return b
	return null
	
func take(amount: int) -> int:
	var given = min(amount, stock)
	stock -= given
	return given
