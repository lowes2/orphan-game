extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var status_label: Label = %StatusLabel
@export var catchup : ProgressBar
@export var drain_speed = 2.0
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var stamina_label: Label = %StaminaLabel

func connect_to_player(player) -> void:
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	_on_health_changed(player.current_health, player.max_health)

	_on_stamina_changed(player.current_stamina, player.max_stamina)

func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	status_label.text = "HEALTH\n %d / %d" % [current, maximum]
	

func _on_stamina_changed(current:float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
	if(current <= 15.0):
		stamina_label.text = "Stamina running low!"
	else:
		stamina_label.text=""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect_to_player(get_tree().get_first_node_in_group("player"))
	catchup.value = health_bar.value

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not catchup.value == health_bar.value:
		catchup.value = lerp(catchup.value, health_bar.value, delta * drain_speed)
		 
