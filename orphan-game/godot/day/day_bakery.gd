extends Node2D

const CUSTOMER = preload("res://tscn/DAY_customer.tscn")

func _ready():
	$SpawnTimer.timeout.connect(spawn)

func spawn():
	var c = CUSTOMER.instantiate()
	add_child(c)
	c.global_position = get_tree().get_first_node_in_group("door").global_position
