extends CharacterBody2D

enum Facing { LEFT, RIGHT }

var PLAYER_HUMANOID_MOVEMENT_SCENE: PackedScene = preload("res://scenes/creature/humanoid/movement/player_humanoid_movement.tscn")

var direction

@onready var areas: Node2D = get_node_or_null("Areas")

signal died


func get_possessed():
	if self != get_tree().get_nodes_in_group('player')[0]:
		printerr('possession logic not implemented for creature')


func add_player_movement():
	var player_movement = PLAYER_HUMANOID_MOVEMENT_SCENE.instantiate()
	add_child(player_movement)
