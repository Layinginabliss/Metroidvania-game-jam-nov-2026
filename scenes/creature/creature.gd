extends CharacterBody2D

var PLAYER_CONTROLLER: PackedScene = preload("res://scenes/creature/main_character/player_controller.tscn")

var direction

signal died


func get_possessed():
	if self != get_tree().get_nodes_in_group('player')[0]:
		printerr('possession logic not implemented for creature')


func add_player_control():
	var player_movement = PLAYER_CONTROLLER.instantiate()
	add_child(player_movement)
