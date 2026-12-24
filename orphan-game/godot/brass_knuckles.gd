extends Item

func _init():
	sellable = false
	item_name = "brass knuckles"
	type = "equipment"

func use_on(target, _player) -> bool:
	if target.has_method("punch"):
		target.punch(GameState.knuckle_tier)
		return true
	return false
