extends CharacterBody2D

class_name Creature

@export var attacking: = false

var PLAYER_CONTROLLER: PackedScene = preload("res://scenes/creature/main_character/player_controller.tscn")

signal died


var direction: float


func ability_1(): #B
	pass
	
func ability_2(): #LT
	pass


func take_damage():
	pass

func _add_player_controller():
	add_child(PLAYER_CONTROLLER.instantiate())
