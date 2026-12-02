extends Creature

const GRAVITY := 4000
const JUMP_VELOCITY := -1300
const MAX_FALL_SPEED := 2000.0
const HOLD_UNPOSSESS_SECONDS = 3

# Advance expression variables for animation tree
@export var charging = false
@export var punching = false

@onready var sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")

@onready var areas: Node2D = get_node("Areas")
@onready var possess_btn = get_node("PossessBtn")

var is_possessed := false

var _player_in_notice_area: CharacterBody2D
var _ability_target: CharacterBody2D


func _ready() -> void:
	get_tree().get_first_node_in_group('player').dodged.connect(_on_player_dodged)


func _input(event: InputEvent) -> void:
	if is_possessed:
		if event.is_action_pressed("unpossess") and Globals.player_control:
			die_after_possession()


func _physics_process(delta: float) -> void:
	print(_ability_target)
	# Handle facing direction - TODO get animation to handle
	if direction < 0:
		sprite.flip_h = true
		areas.scale.x = -1
	elif direction > 0:
		sprite.flip_h = false
		areas.scale.x = 1
		

	if not is_possessed:
		ai_y_movement(delta)
		ai_x_movement()
		
		move_and_slide()


func ai_y_movement(delta):
	# apply gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# clamp fall speed
	if velocity.y > MAX_FALL_SPEED:
		velocity.y = MAX_FALL_SPEED
		

func ai_x_movement():
	# chasing
	if _player_in_notice_area != null and not punching and not  _player_in_notice_area.dodging:
		var distance_diff = _player_in_notice_area.global_position.x - global_position.x
		direction = signf(distance_diff)
		charging = true

		if abs(distance_diff) < 10: #Handles when player is in front/behind enemy
			velocity.x = 0
			charging = false
		else:
			velocity.x = direction * RUN_SPEED
	else:
		velocity.x = 0.0
		charging = false
		

# Handle possession
func become_possessed():
	is_possessed = true
	_add_player_controller()
	for area in areas.get_children():
		area.monitorable = false
		area.monitoring = false
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art
	possess_btn.hide()


func ability_1(target: CharacterBody2D):
	_ability_target = target
	punching = true


# Triggered by animation player
func punch():
	if _ability_target != null:
		_ability_target.take_damage()
		_ability_target.disable_ability_1_against(self)
		_ability_target.stop_ability_1()
	possess_btn.hide()


func _on_player_dodged(target: CharacterBody2D):
	if target == self:
		_ability_target = null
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


func _on_notice_area_entered(player_hurtbox: Area2D) -> void:
	_player_in_notice_area = player_hurtbox.get_parent().get_parent()


func _on_notice_area_exited(_player_hurtbox: Area2D) -> void:
	_player_in_notice_area = null


func _on_ability_range_area_entered(creature_hurtbox: Area2D) -> void:
	ability_1(creature_hurtbox.get_parent().get_parent())


func _on_ability_range_area_exited(_creature_hurtbox: Area2D) -> void:
	_ability_target = null
	possess_btn.hide()
	punching = false
