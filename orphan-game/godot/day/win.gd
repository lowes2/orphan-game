extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$VBoxContainer/Stats.text = "Took %d days\n%d orphans rescued" % [GameState.day, GameState.orphans]
	$VBoxContainer/Again.pressed.connect(GameState.reset)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
