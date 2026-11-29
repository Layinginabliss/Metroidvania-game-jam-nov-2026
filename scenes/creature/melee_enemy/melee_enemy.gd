extends Creature

const HOLD_UNPOSSESS_SECONDS = 3
var MELEE_AI_CONTROLLER: PackedScene = preload("res://scenes/creature/melee_enemy/melee_ai_controller.tscn")

@onready var sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")
@onready var possessable_area: Area2D = get_node("Areas/PossessableArea")

@onready var ability_delay_timer: Timer = get_node("Timers/AbilityDelayTimer")
@onready var areas: Node2D = get_node("Areas")


var _is_possessed := false
var _player_in_range := false
var _player: CharacterBody2D

signal player_noticed(player: CharacterBody2D)
signal player_in_ability_range(player: CharacterBody2D)

	
func _input(event: InputEvent) -> void:
	if _is_possessed:
		if event.is_action_pressed("unpossess") and Globals.player_control:
			_die_after_possession()


func _physics_process(_delta: float) -> void:
	# Handle facing direction - TODO get animation to handle
	if direction < 0:
		sprite.flip_h = true
		areas.scale.x = -1
	elif direction > 0:
		sprite.flip_h = false
		areas.scale.x = 1
		

# Get possessed logic
func become_possessed():
	_is_possessed = true
	use_player_controller()
	

func use_player_controller():
	var controller = get_node_or_null('MeleeAiController')
	
	if controller:
		controller.queue_free()
	
	_add_player_controller()
	possessable_area.monitorable = false
	possessable_area.monitoring = false
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art


func ability_1():
	_punch()


func _punch():
	ability_delay_timer.start()
		
	await ability_delay_timer.timeout
	
	anim.play_or_restart('ability_1') #also plays sound
	
	if _player.dodged:
		_player_in_range = false
		possessable_area.possess_btn.show()
	
	if _player_in_range and not _is_possessed:
		_player.take_damage()
	
	_player.enable_dodge(false)
	possessable_area.possess_btn.hide()


# Become un-possesssed
func _die_after_possession():
	get_node('PlayerController').finish_movement_then_queue_free()
	var player = get_tree().get_first_node_in_group('player')
	player.resume_player_control()
	sprite.modulate = Color.WHITE # TODO Remove once we do proper art
	_is_possessed = false
	# TODO Implement death
	queue_free()


func _on_notice_area_entered(area: Area2D) -> void:
	_player = area.get_parent()
	anim.play_or_restart('charge')
	player_noticed.emit(area.get_parent())


func _on_notice_area_exited(_area: Area2D) -> void:
	_player = null
	anim.play_or_restart('idle')
	player_noticed.emit(null)


func _on_ability_range_area_entered(area: Area2D) -> void:
	_player_in_range = true
	player_in_ability_range.emit(true)
	_player.enable_dodge(true)


func _on_ability_range_area_exited(area: Area2D) -> void:
	_player_in_range = false
	player_in_ability_range.emit(false)
	_player.enable_dodge(false)
