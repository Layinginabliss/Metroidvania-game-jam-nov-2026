extends "res://scenes/creature/creature.gd"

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

func _physics_process(_delta: float) -> void:
	if _is_possessed:
		if Input.is_action_pressed("unpossess") and Globals.player_control:
			_become_lucid()
			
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
	
	$Sounds/AttackSound.play()
	
	if _player_in_range:
		_player.take_damage()


# Become un-possesssed
func _become_lucid():
	get_node('PlayerController').finish_movement_then_queue_free()
	var player = get_tree().get_first_node_in_group('player')
	player.resume_player_control()
	_restore_ai_control()
	sprite.modulate = Color.WHITE # TODO Remove once we do proper art
	possessable_area.monitorable = true
	possessable_area.monitoring = true
	_is_possessed = false


func _restore_ai_control():
	# TODO what happens after we unpossess a creature? Restore AI control or just die?
	add_child(MELEE_AI_CONTROLLER.instantiate())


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


func _on_ability_range_area_exited(area: Area2D) -> void:
	_player_in_range = false
	player_in_ability_range.emit(false)
