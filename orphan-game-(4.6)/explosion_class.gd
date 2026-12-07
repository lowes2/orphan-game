class_name Explosion
extends Node

static var explosion_scene = preload("res://explosion.tscn")

static func create():
	return explosion_scene.instantiate()
