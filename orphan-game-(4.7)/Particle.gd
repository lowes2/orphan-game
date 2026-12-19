class_name Particle
extends Node

static var explosion_scene = preload("res://tscn/explosion.tscn")
const PARTICLES := {
	"explosion": preload("res://tscn/explosion.tscn"),
	"sparks": preload("res://tscn/sparks.tscn"),
}

#loc -> which node is calling it (so it has a place to spawn
#name -> name of the particle to spawn
#returns the particle added, but is not strictly necessary
#the only problem is that its maybe harder to edit the particle after it spawns? 
#idk man im p sure that's why it returns the particle afterwards
static func create(loc: Node3D, particle_name: String):
	
	var to_add = PARTICLES.get(particle_name).instantiate()
	#by the way if you add a child it'll inherit the movement and scale and stuff
	#and we kinda dont want that
	#to get around this we use get_tree().current_scene.add_child()
	#however get_tree() is not a static method
	#so we use Engine.get_main_loop( instead.
	#do you get it? idk man i dont think anyone'll read this but wtv
	Engine.get_main_loop().current_scene.add_child(to_add)
	to_add.global_position = loc.global_position
	return to_add
	
