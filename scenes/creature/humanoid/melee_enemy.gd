extends "res://scenes/creature/creature.gd"

@onready var possessable_area: Area2D = get_node("Possessable")


func get_possessed(player_movement: Node):
	$AiHumanoidMovement.queue_free()
	add_child(player_movement)
	_disable_possession_area()


func _disable_possession_area():
	possessable_area.monitorable = false
	possessable_area.monitoring = false
