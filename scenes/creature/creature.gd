extends CharacterBody2D

enum Facing { LEFT, RIGHT }

var PLAYER_HUMANOID_MOVEMENT_SCENE: PackedScene = preload("res://scenes/creature/humanoid/movement/player_humanoid_movement.tscn")
var AI_HUMANOID_MOVEMENT_SCENE: PackedScene = preload("res://scenes/creature/humanoid/movement/ai_humanoid_movement.tscn")

var sprite: AnimatedSprite2D
var movement
var movement_scene: PackedScene
var direction

@onready var areas: Node2D = get_node_or_null("Areas")

signal died


func switch_movement_node(new_movement: Node):
	self.movement.queue_free()
	add_child(new_movement)
