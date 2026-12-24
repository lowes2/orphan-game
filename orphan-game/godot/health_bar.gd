extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var status_label: Label = %StatusLabel
@export var catchup : ProgressBar
@export var drain_speed : float = 2.0
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var stamina_label: Label = %StaminaLabel
@export var sus_particle : GPUParticles2D
@export var sus_bar : ProgressBar
@export var crosshair : TextureRect
@export var crosshair_active : TextureRect
@export var money_counter : Label
var actual_sus : float
var default_loc : Vector2
var max_loc : Vector2

const SLOT_SIZE = Vector2(2048, 2048)
var blank : ImageTexture

@export var slots : Array[Button]

var inventory_ref = null

func connect_to_player(player) -> void:
	inventory_ref = player.INVENTORY
	default_loc = sus_particle.global_position
	player.health_changed.connect(_on_health_changed)
	player.INVENTORY.slot_changed.connect(_on_slot_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.sus_changed.connect(_on_sus_changed)
	player.INVENTORY.money_changed.connect(_on_money_changed)
	_on_health_changed(player.current_health, player.max_health)
	_on_sus_changed(player.current_suspicion, player.max_suspicion)
	_on_stamina_changed(player.current_stamina, player.max_stamina)

func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = lerp(health_bar.value, current * 1.0, 1.0)
	status_label.text = "HEALTH %d / %d" % [current, maximum]



#add a thing to make it obvious which item you have selected
func _on_slot_changed(slot : int, item_name : String):
	highlight_selected()
	if item_name == "idle":
		#default icon
		slots[slot].icon = blank
		return
	var item_to_add = ItemDB.REGISTRY[item_name].instantiate()
	#there's a default icon now i thnk
	slots[slot].icon = item_to_add.get_icon()
	item_to_add.queue_free()

# makes the equipped slot bright with a neon green border, and fades the others
var selected_style : StyleBoxFlat = null

func make_selected_style(px_scale: float) -> StyleBoxFlat:
	# the slot grid is scaled way down in hud.tscn (about 0.038x), so sizes are
	# divided by that scale to come out as real on-screen pixels
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.15, 0.15, 0.15, 0.6)
	st.border_color = Color(0.22, 1.0, 0.08)      # neon green
	st.set_border_width_all(int(6 / px_scale))    # 6 px on screen
	st.set_corner_radius_all(int(4 / px_scale))
	st.set_content_margin_all(8 / px_scale)       # keep the icon inside the border
	return st

func highlight_selected():
	if inventory_ref == null:
		return
	if selected_style == null:
		selected_style = make_selected_style(slots[0].get_global_transform().get_scale().x)
	for i in slots.size():
		var on = i == inventory_ref.selected
		slots[i].modulate = Color(1, 1, 1, 1) if on else Color(1, 1, 1, 0.35)
		for state in ["normal", "hover", "pressed", "focus"]:
			if on:
				slots[i].add_theme_stylebox_override(state, selected_style)
			else:
				slots[i].remove_theme_stylebox_override(state)

func _on_money_changed(amount: int, total_money: int, item_secured: String):
	money_counter.set_text(str("$", total_money, " secured") + str("\n +", amount, " (",item_secured,")")) 

func _on_interact_changed(active:bool) -> void:
	if active:
		crosshair.visible = false
		crosshair_active.visible = true
	else:
		crosshair.visible = true
		crosshair_active.visible = false
		

func _on_stamina_changed(current:float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
	if(current <= 15.0):
		stamina_label.text = "Stamina running low!"
	else:
		stamina_label.text=""

func _on_sus_changed(current: float, maximum: int) -> void:
	#store the desired suspicion value, the bar will slowly get to this spot
	actual_sus = current
	#the idea is that as suspicion increases, the particle intensity will increase as well
	sus_particle.amount = max(current / 2, 4)
	sus_bar.max_value = maximum
	
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect_to_player(get_tree().get_first_node_in_group("player"))
	catchup.value = health_bar.value
	var blank_image = Image.create(SLOT_SIZE.x, SLOT_SIZE.y, false, Image.FORMAT_RGBA8)
	blank = ImageTexture.create_from_image(blank_image)
	for slot in slots:
		slot.custom_minimum_size = Vector2(SLOT_SIZE)
		slot.expand_icon = true
		slot.icon = blank

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#make the bars catch up to their actual values. it's slightly different for the suspicion bar b/c it goes down instead of up
	#butr because louis was smart we use lerp so it goes value 1 to 2 anyways
	if not catchup.value == health_bar.value:
		catchup.value = lerp(catchup.value, health_bar.value, delta * drain_speed)
	if sus_bar.value != actual_sus:
		sus_bar.value = lerp(sus_bar.value, actual_sus, delta * drain_speed)
		sus_particle.global_position = default_loc + Vector2(sus_bar.size.x * (sus_bar.value/sus_bar.max_value), 0)
		
