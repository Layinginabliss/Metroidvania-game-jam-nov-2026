extends CharacterBody2D

enum Facing { LEFT, RIGHT }


var direction

@onready var areas: Node2D = get_node_or_null("Areas")

signal died


func get_possessed(_player_movement: Node):
	if self not in get_tree().get_nodes_in_group('player'):
		printerr('get_possessed logic not implemented')
