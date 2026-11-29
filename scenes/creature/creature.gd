extends CharacterBody2D

var PLAYER_CONTROLLER: PackedScene = preload("res://scenes/creature/main_character/player_controller.tscn")

var direction

signal died


func _add_player_controller():
	add_child(PLAYER_CONTROLLER.instantiate())
