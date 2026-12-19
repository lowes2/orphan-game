class_name Explosion
extends Node


#USELESS class

static var explosion_scene = preload("res://tscn/explosion.tscn")

static func create():
	return explosion_scene.instantiate()
