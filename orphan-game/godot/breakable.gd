extends StaticBody3D

@export var hp:=2
@export var drop:= "pills"

func punch(damage: int):
	hp -= damage
	if hp <= 0:
		if drop != "":
			ItemDB.spawn(drop, global_position + Vector3.UP)
		queue_free()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
