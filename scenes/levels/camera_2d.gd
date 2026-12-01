extends Camera2D

var track_creature: CharacterBody2D

func _process(delta) -> void:
	if track_creature:
		global_position = lerp(global_position, track_creature.global_position, 0.1)
	else:
		var player = get_tree().get_first_node_in_group('player')
		global_position = lerp(global_position, player.global_position, 0.1)
