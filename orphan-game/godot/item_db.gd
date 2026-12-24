extends Node

const REGISTRY :={
	"orphan": preload("res://tscn/orphan.tscn"),
	"pills": preload("res://tscn/pills.tscn"),
	"junk": preload("res://tscn/junk.tscn"),
	"wire cutters": preload("res://tscn/wire_cutters.tscn"),
	"brass knuckles": preload("res://tscn/brass_knuckles.tscn")
}

const BLACKLIST := ["orphan", "idle", "junk"]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

#in case you don't want to use registry idk bro
func retrieve(item_name: String):
	return REGISTRY[item_name]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

#returns true if the item is found on the blacklist.
func is_blacklisted(item_name : String):
	return BLACKLIST.find(item_name) != -1

func spawn(item_name: String, pos: Vector3) -> Node3D:
		if not REGISTRY.has(item_name):
			push_error("no item in registry called " + item_name)
			return null
		var item = REGISTRY[item_name].instantiate()
		get_tree().current_scene.add_child(item)
		item.global_position = pos
		return item
