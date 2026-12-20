extends Node2D

@export var day_length := 180.0
var time_left :=0.0


const CUSTOMER = preload("res://tscn/DAY_customer.tscn")

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$SpawnTimer.timeout.connect(spawn)
	time_left = day_length

func _process(delta):
	time_left-= delta
	if time_left<=0:
		GameState.start_night()
	

func spawn():
	var c = CUSTOMER.instantiate()
	add_child(c)
	c.global_position = get_tree().get_first_node_in_group("door").global_position

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
