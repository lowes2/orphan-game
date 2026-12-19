class_name Tray
extends StaticBody2D

@export var product_name : String = "bread"
@export var capacity : int = 10
@export var price : int = 5

var stock := 0 

func add(amount: int) -> int:
	var space = capacity - stock
	var accepted = min(amount, space)
	stock += accepted
	return accepted
	
func _process(_delta) -> void:
	$Label.text = "%s: %d/%d" % [product_name, stock, capacity]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func take(amount: int) -> int:
	var given = min(amount, stock)
	stock -= given
	return given
