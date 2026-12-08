extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var status_label: Label = %StatusLabel
@export var catchup : ProgressBar
@export var drain_speed = 2.0
@export var sus_particle : GPUParticles2D
@export var sus_bar : ProgressBar
var default_loc : Vector2
var max_loc : Vector2
func connect_to_player(player) -> void:
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.current_health, player.max_health)
	player.sus_changed.connect(_on_sus_changed)
	_on_sus_changed(player.current_suspicion, player.max_suspicion)
	


func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	status_label.text = "HEALTH\n %d / %d" % [current, maximum]
	
func _on_sus_changed(current: int, maximum: int) -> void:
	sus_bar.max_value = maximum
	sus_bar.value = current
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect_to_player(get_tree().get_first_node_in_group("player"))
	catchup.value = health_bar.value

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not catchup.value == health_bar.value:
		catchup.value = lerp(catchup.value, health_bar.value, delta * drain_speed)
		 
