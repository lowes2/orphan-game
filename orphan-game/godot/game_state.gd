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
	get_tree().change_scene_to_file("res://tscn/world.tscn")

func start_day():
	day+=1
	phase = "day"
	time_left = DAY_LENGTH
	get_tree().change_scene_to_file("res://tscn/DAY_bakery.tscn")
	
