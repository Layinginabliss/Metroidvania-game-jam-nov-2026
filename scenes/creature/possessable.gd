class_name Possessable extends Creature

@onready var sprite: AnimatedSprite2D
@onready var areas: Node2D
@onready var possess_btn

var is_possessed := false

var player_in_notice_area: CharacterBody2D
var ability_target: CharacterBody2D


func _ready() -> void:
	get_tree().get_first_node_in_group('player').dodged.connect(_on_player_dodged)


func _input(event: InputEvent) -> void:
	if is_possessed:
		if event.is_action_pressed("unpossess"):
			die_after_possession()


# Handle possession
func become_possessed():
	is_possessed = true
	_add_player_controller()
	for area in areas.get_children():
		area.monitorable = false
		area.monitoring = false
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art
	possess_btn.hide()


func _on_player_dodged(target: CharacterBody2D):
	if target == self:
		ability_target = null
		possess_btn.show()


# Become un-possesssed
func die_after_possession():
	get_node('PlayerController').finish_movement_then_queue_free()
	var player = get_tree().get_first_node_in_group('player')
	player.unpossess_creature()
	sprite.modulate = Color.WHITE # TODO Remove once we do proper art
	is_possessed = false
	# TODO Implement death
	queue_free()
