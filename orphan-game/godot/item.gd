class_name Item
extends CharacterBody3D

@export var item_name : String = ""

func _ready():
	add_to_group("item")

func pick_up() -> String: 
	queue_free()
	return item_name
