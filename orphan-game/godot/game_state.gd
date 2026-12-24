extends Node

var money := 0
var orphans := 3
var day := 1
var mortage_left := 5000

const DAY_LENGTH := 180.0
const NIGHT_LENGTH := 300.0

var phase := "day"
var time_left := DAY_LENGTH
var label : Label

var health := 100
var packed_food := 0
var running := true

const UPGRADES := [
	{"id": "bone_lube", "name": "Bone Lubricant (+35% speed)", "cost": 100, "needs": ""},
	{"id": "heating_pad", "name": "Heating Pad (stamina regen)", "cost":150, "needs": "bone_lube" },
	{"id": "asthma", "name": "Asthma Medication (+stamina)", "cost": 200, "needs": "heating_pad" },
	{"id": "belt", "name": "Utility Belt (+1 item slot)", "cost": 250, "needs": "" },
	{"id": "iron_knees", "name": "Iron Knees (slide)", "cost": 150, "needs": ""},
	{"id": "jet_knees", "name": "Jet Knees (higher jump)", "cost": 300, "needs": "iron_knees"},
	{"id": "plant", "name": "Suspicious Plant (+1 min night)", "cost":200, "needs":""},
	{"id": "powder", "name": "Suspicious Powder (+2 min night)", "cost": 400, "needs":"plant"}
]
var owned := []

const SHOP := {"pills": 20, "wire cutters": 60, "brass knuckles": 80}
const KNUCKLE_NAMES := ["", "Brass", "Silver", "Gold"]
const KNUCKLE_COSTS := [0, 0, 150, 300]
var knuckle_tier := 1

var equipment := []

const MODIFIERS := ["Tighter Security", "Blast Doors", "Uphill Walk", "Baby Monitor"]
var next_modifier := ""

func has_upgrade(id): return id in owned
func roll_modifier():
	next_modifier = MODIFIERS.pick_random()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	label = Label.new()
	label.add_theme_font_size_override("font_size", 28)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	layer.add_child(label)
	call_deferred("detect_phase")
	
func _unhandled_input(event):
	if event.is_action_pressed("skip_phase"):
		time_left = 0
		
func detect_phase():
	var path = get_tree().current_scene.scene_file_path
	phase = "night" if path.ends_with("world.tscn") else "day"
	time_left = NIGHT_LENGTH if phase == "night" else DAY_LENGTH

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not running:
		return
	time_left -= delta
	var s = max(int(time_left), 0)
	label.text = "%s %d 	%d:%02d " % [phase.capitalize(), day, s/60, s%60]
	if time_left <= 0:
		if phase == "day":
			start_night()
		else:
			start_day()
			

func start_night():
	phase = "night"
	time_left = NIGHT_LENGTH
	if has_upgrade("plant"): time_left += 60
	if has_upgrade("power"): time_left += 120
	get_tree().change_scene_to_file("res://tscn/world.tscn")

func start_day():
	var p = get_tree().get_first_node_in_group("player")
	if p: 
		health = p.current_health
		for item in p.INVENTORY.inventory:
			if item in SHOP and equipment.size()<2:
				equipment.append(item)
	day+=1
	phase = "day"
	time_left = DAY_LENGTH
	roll_modifier()
	get_tree().change_scene_to_file("res://tscn/day/DAY_bakery.tscn")
	
func win():
	running = false
	label.visible = false
	get_tree().change_scene_to_file("res://tscn/day/win.tscn")

func reset():
	money = 0; orphans = 3; day = 1; mortage_left = 5000; knuckle_tier=1;
	owned.clear(); equipment.clear(); packed_food = 0; health = 100;
	running = true; label.visible = true
	phase = "day"; time_left = DAY_LENGTH
	get_tree().change_scene_to_file("res://tscn/day/DAY_bakery.tscn")
