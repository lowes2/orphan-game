extends RayCast3D


@export var inner_beam : MeshInstance3D
@export var outer_beam : MeshInstance3D
@export var beam_particles : GPUParticles3D

func _ready():
	pass
	
	
func _process(_delta: float):
	var cast
	force_raycast_update()
	
	if is_colliding():
		cast = to_local(get_collision_point())
		#make the beam height match the laser idk man its p obvbiousdfa
		
		outer_beam.mesh.height = cast.y
		outer_beam.position.y = cast.y / 2
		inner_beam.mesh.height = cast.y
		inner_beam.position.y = cast.y / 2
		
		#sorry had a stroke at the alst comment
		#anyways this moves the beam particles to the laser thing
		beam_particles.position.y = cast.y
