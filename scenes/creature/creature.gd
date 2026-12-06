extends CharacterBody2D

class_name Creature

var PLAYER_CONTROLLER: PackedScene = preload("res://scenes/creature/main_character/player_controller.tscn")

signal died


var direction: float
var ability_1_enabled_against = {}
var ability_in_progress := false


func ability_1(): #B
	pass
	
func ability_2(): #LT
	pass


func _add_player_controller():
	add_child(PLAYER_CONTROLLER.instantiate())
