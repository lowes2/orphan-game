extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var status_label: Label = %StatusLabel

func connect_to_player(player) -> void:
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.current_health, player.max_health)
	
func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	status_label.text = "HEALTH\n %d / %d" % [current, maximum]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect_to_player(%Node3D2)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
