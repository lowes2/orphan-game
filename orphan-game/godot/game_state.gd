extends Node

var money := 0
var orphans := 3
var day := 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func start_night():
	get_tree().change_scene_to_file("res://tscn/world.tscn")

func start_day():
	day+=1
	get_tree().change_scene_to_file("res://tscn/DAY_bakery.tscn")
	
