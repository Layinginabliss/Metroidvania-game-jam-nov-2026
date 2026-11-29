extends Camera2D

var track_creature: CharacterBody2D

func _process(delta) -> void:
	# TODO handle tracking when node is freed
	if track_creature:
		global_position = lerp(global_position, track_creature.global_position, 0.1)
