extends Item

func _init():
	sellable = false
	item_name = "wire cutters"
	type = "equipment"
	
func use(player: Node3D):
	print("healing player")
	player.heal(heal)
