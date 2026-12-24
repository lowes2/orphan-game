extends StaticBody2D

@export_enum("library", "computer", "crystal") var kind := "library"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = {"library": "Library", "computer": "Computer", "crystal": "Crystal Ball"}[kind]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
