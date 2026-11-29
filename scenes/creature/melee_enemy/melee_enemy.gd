extends "res://scenes/creature/creature.gd"

const HOLD_UNPOSSESS_SECONDS = 3
var MELEE_AI_CONTROLLER: PackedScene = preload("res://scenes/creature/melee_enemy/melee_ai_controller.tscn")

@onready var sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")
@onready var possessable_area: Area2D = get_node("Possessable")

var _is_possessed := false

func _physics_process(delta: float) -> void:
	if _is_possessed:
		if Input.is_action_pressed("unpossess") and Globals.player_control:
			_become_lucid()


func become_possessed():
	_is_possessed = true
	use_player_controller()
	

func use_player_controller():
	var control = get_controller_node()
	
	if control:
		control.queue_free()
	
	_add_player_controller()
	possessable_area.monitorable = false
	possessable_area.monitoring = false
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art


func _become_lucid():
	get_node('PlayerController').finish_movement_then_queue_free()
	var player = get_tree().get_first_node_in_group('player')
	player.resume_player_control()
	_restore_ai_control()
	possessable_area.monitorable = true
	possessable_area.monitoring = true
	_is_possessed = false


func _restore_ai_control():
	# TODO what happens after we unpossess a creature? Restore AI control or just die?
	add_child(MELEE_AI_CONTROLLER.instantiate())
	sprite.modulate = Color.WHITE # TODO Remove once we do proper art

func _on_notice_area_area_entered(area: Area2D) -> void:
	_start_chase(area.get_parent())
	

func _start_chase(player: CharacterBody2D):
	anim.play_or_restart('charge')
	
	var control = get_controller_node()
	
	if control:
		control.player = player
		control.is_chasing = true
	
	
func get_controller_node():
	var control = get_node_or_null('PlayerController')
	control = get_node_or_null('MeleeAiController') if control == null else control
	return control
