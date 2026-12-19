class_name Building
extends StaticBody2D

@export var product_name : String = "bread"
@export var base_interval : float = 2.0
@export var upgrade_cost : int = 50
@export var work_range : float = 160

var level := 1
var orphans := 0
var stock := 0
var progress := 0.0
var worker : Node2D = null

func get_rate() -> float:
	var rate = 1.0 / base_interval
	rate *= pow(5, level - 1)
	rate *= pow(2, orphans)
	if worker != null:
		rate *= 10
	return rate

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if worker and global_position.distance_to(worker.global_position) > work_range:
		worker = null
	progress += get_rate()*delta
	while progress >= 1.0:
		progress -= 1.0
		stock +=1 
	$Label.text = "%s: %d\nLvl %d 👶%d" % [product_name, stock, level, orphans]
	
func interact(player):
	# E toggles working
	worker = null if worker else player

func upgrade(player):
	if player.money < upgrade_cost:
		print("not enough money")
		return
	player.money -= upgrade_cost
	player.money_changed.emit(-upgrade_cost, player.money, "upgrade")
	level+=1
	upgrade_cost *= 2
