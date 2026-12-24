extends Node3D

@export var gridSize: int = 45 #tile side (45x45) subject to change
@export var cell_size: float 3.0 #meters per tile
@export var maxIterations: int = 1000 #please fill the whole grid or it'll be embarrassing

#room sizes
const SIZE_SMALL = 1
const SIZE_MEDIUM = 3
const SIZE_LARGE = 7

#grid (i know my comments are great arent they (its why tim tim gave me a C in Q4))
var grid: Array = []
var activeNodes: Array = []

class generation_node:
	var pos: Vector2i
	var entry_dir: Vector2i

func _ready() -> void
	randomize()
	init_grid()
	gen_map()
	print("done")

func init_grid() -> void
	grid = []
	for x in range(gridSize):
		var col = []
		for y in range(gridSize):
			col.append(false) #cause like theres nothing there yet read my design plan (insert image of smug reddit mod)
		grid.append(col)

func gen_map() -> void:
	#the start block is at the centermost bottom block cause like read my design plan
	var startPos = Vector2i(gridSize/2, gridSize-1)

	#buuuttt am i realllly sure thats in bounds?
	if is_in_bounds(startPos):
		grid[startPos.x][startPos.y] = true
		spawn_room_node(start_pos, SIZE_SMALL, "small_room", Vector2i.ZERO)
		add_node(start_pos + Vector2i(0, -1), Vector2i(0, -1))

func pick_size() -> int:
	var roll = randf()
	
	#mmmm small room maxxing
	if roll < 0.7:
		return SIZE_SMALL
	elif roll < 0.95:
		return SIZE_MEDIUM
	else:
		return SIZE_LARGE

func try_spawn_room(node: generation_node) ->
	var current_size = pick_size()

	while current_size >= SIZE_SMALL:
		if can_place_room(node.pos, current_size, node.entry_dir):
			var room_name = get_room_name(current_size)
			var top_left = calc_top_left(node.pos, current_size, node.entry_dir)

			place_room(top_left, current_size, node.entry_dir)
			spawn_room_node(top_left, current_size, room_name, node.entry_dir)
			return
		
		#try all the rooms
		if current_size == SIZE_LARGE:
			current_size = SIZE_MEDIUM
		elif current_size == SIZE_MEDIUM:
			current_size = SIZE_SMALL
		else:
			break

		
		#gulp my shivers are timbered
		if is_in_bounds(node.pos) and not grid[node.pos.x][node.pos.y]
			grid[node.pos.x][node.pos.y] = true
			spawn_room_node(node.pos, SIZE_SMALL, "small_room", node.entry_dir)


func get_room_name(size: int) -> String:
	match size:
		SIZE_SMALL: return "small_room"
		SIZE_MEDIUM: return "medium_room"
		SIZE_LARGE: return "large_room"
	return "small_room"

func calc_top_left(pos: Vector2i, size: int, entry_dir: Vector2i) -> Vector2i:
	if size == SIZE_SMALL: #ha just like us for real am i right fellas *open hand for dap up
		return pos
	
	var half = size / 2
	var top_left = pos

	#im sure theres a better way but like this works too so go away
	if entry_dir.y == 1:
		top_left = pos - Vector2i(half, 0)
	elif entry_dir.y == -1:
		top_left = pos - Vector2i(half, size - 1)
	elif entry_dir.x == 1:
		top_left = pos - Vector2i(0, half)
	elif entry_dir.x == -1:
		top_left = pos - Vector2i(size - 1, half)

	return top_left


func can_place_room(pos: Vector2i, size: int, entry_dir: Vector2i) -> Vector2i:
	var top_left = calc_top_left(pos, size, entry_dir)

	for x in range(top_left.x, top_left.x + size):
		for y in range(top_left.y, top_left.y + size):
			var pp = Vector2i(x, y) #hheeheh Euthanize me.
			if not is_in_bounds(pp) or grid[pp.x][pp.y]:
				return false
	return true

func place_room(top_left: Vector2i, size: int, entry_dir: Vector2i) -> void:
	for x in range(top_left.x, top_left.x + size):
		for y in range(top_left.y, top_left.y + size):
			grid[x][y] = true
		
	gen_exit_nodes(top_left, size, entry_dir)

func spawn_room_node(top_left: Vector2i, size: int, room_name, String, incoming_dir: Vector2i) -> void
	var mesh_instance = MeshInstance3D.new()
	var box = BoxMesh.new()

	#scales off size
	box.size = Vector3(size * cell_size, 3.0, size * cell_size)
	mesh_instance.mesh = box
	mech_instance.name = room_name

	var center_x = (top_left.x + (size / 2.0)) * cell_size
	var center_y = (top_left.y + (size / 2.0)) * cell_size

	mesh_instance.global_position = Vector3(center_x, 1.5, center_z)
	add_child(mesh_instance)

func gen_exit_nodes(top_left: Vector2i, size: int, incoming_dir: Vector2i) -> void
	
	var half = size/2
	var pot_exits = []

	if size == SIZE_SMALL:
		pot_exits = [
				{"pos": top_left + Vector2i(0, -1), "dir": Vector2i(0, -1)}
				{"pos": top_left + Vector2i(0, 1), "dir": Vector2i(0, 1)}
				{"pos": top_left + Vector2i(-1, 0), "dir": Vector2i(-1, 0)}
				{"pos": top_left + Vector2i(1, 0), "dir": Vector2i(1, 0)}
		]
	else:
		var center_top = top_left + Vector2i(half, 0)
		var center_bottom = top_left + Vector2i(half, size-1)
		var center_left = top_left + Vector2i(0, half)
		var center_right = top_left + Vector2i(size-1, half)

		potential_exits = [
			{"pos": center_top + Vector2i(0, -1), "dir": Vector2i(0, -1)}
			{"pos": center_bottom + Vector2i(0, 1), "dir": Vector2i(0, 1)}
			{"pos": center_left + Vector2i(-1, 0), "dir": Vector2i(-1, 0)}
			{"pos": center_right + Vector2i(1, 0), "dir": Vector2i(1, 0)}
		]
		
	for i in pot_exits:
		if i["dir"] != -incoming_dirand is_in_bounds(i["pos"]):
			if not grid[i["pos"].x][i["pos"].y]:
				add_node(i["pos"], i["dir"])

func add_node(pos: Vector2i, dir: Vector2i) -> void:
	var node = GenerationNode.new()
	node.pos = pos
	node.entry_dir = dir
	activeNodes.append(node)

func is_in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < gridSize and p.y >= 0 and p.y < gridSize
