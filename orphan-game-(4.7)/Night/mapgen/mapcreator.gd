extends Node3D

@export var gridSize: int = 45 #tile side (45x45) subject to change
@export var cellSize: float 3.0 #meters per tile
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
	var entryDir: Vector2i

func _ready() -> void
	dementia_simulator()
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
	#actually now that i think about it go away this is my part
	var startPos = Vector2i(gridSize/2, gridSize-1)

	if is_in_bounds(startPos):
		#wait shit is in bounds doesnt exist
		#alr now it does
		grid[startPos.x][startPos.y] = true
		# add upward node oh hey i can do a space between # and add whaddyaknow
		add_node(start_pos + Vector2i(0, -1), Vector2i(0, -1))

func pick_size() -> int:
	#pick it boy 

func try_spawn_room(node: generation_node) ->
	#try it boy

func get_room_name(size: int) -> String:
	#get it boy

func calc_top_left(pos: Vector2i, size: int, entryDir: Vector2i) -> Vector2i:
	#calc it boy (calc is short for calculate-or)

func can_place_room(pos: Vector2i, size: int, entryDir: Vector2i) -> Vector2i:
	#can you place it boy

func place_room(top_left: Vector2i, size: int, entryDir: Vector2i) -> void:
	#place it boy

func gen_exit_nodes(top_left: Vector2i, size: int, incoming_dir: Vector2i) -> void
	#gen it boy

func add_node(pos: Vector2i, dir: Vector2i) -> void:
	#i cant say add it boy cause hashtag add is some rgb thing but add it boy

func is_in_bounds(p: Vector2i) -> bool:
	#is it in... wait i can actually do this rn its easy as hell
	return p.x >= 0 and p.x < gridSize and p.y >= 0 and p.y < gridSize
