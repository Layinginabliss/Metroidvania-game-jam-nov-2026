extends Node2D

@onready var parent = get_parent()

var possess_btn

var is_possessed := false
	

func _ready() -> void:
	possess_btn = get_node("PossessBtn")
	get_tree().get_first_node_in_group('player').dodged.connect(_on_player_dodged)


func _input(event: InputEvent) -> void:
	if is_possessed:
		if event.is_action_pressed("unpossess"):
			die_after_possession()


func _on_player_dodged(target: CharacterBody2D):
	if target == self:
		parent.ability_target = null
		possess_btn.show()


func set_possessed():
	is_possessed = true
	possess_btn.hide()


# Become un-possesssed
func die_after_possession():
	get_node('PlayerController').finish_movement_then_queue_free()
	var player = get_tree().get_first_node_in_group('player')
	player.unpossess_creature()
	parent.sprite.modulate = Color.WHITE # TODO Remove once we do proper art
	is_possessed = false
	# TODO Implement death
	parent.queue_free()


func _on_ability_range_area_exited(area: Area2D) -> void:
	possess_btn.hide()
