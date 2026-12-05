extends Creature

const GRAVITY := 4000
const JUMP_VELOCITY := -1300
const MAX_FALL_SPEED := 2000.0
const HOLD_UNPOSSESS_SECONDS = 3
const RUN_SPEED := 450

@onready var sprite = get_node("AnimatedSprite2D")
@onready var areas = get_node("Areas")
@onready var possessable: Node2D = get_node("Possessable")
# Advance expression variables for animation tree
@export var running = false
@export var punching = false

var player_in_notice_area
var ability_target

func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	if direction < 0:
		sprite.flip_h = true
		areas.scale.x = -1
	elif direction > 0:
		sprite.flip_h = false
		areas.scale.x = 1
		

	if not possessable.is_possessed:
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
	if player_in_notice_area != null and not punching and not player_in_notice_area.dodging:
		var distance_diff = player_in_notice_area.global_position.x - global_position.x
		direction = signf(distance_diff)
		running = true

		if abs(distance_diff) < 10: #Handles when player is in front/behind enemy
			velocity.x = 0
			running = false
		else:
			velocity.x = direction * RUN_SPEED
	else:
		velocity.x = 0.0
		running = false
		
		
# Handle possession
func become_possessed():
	possessable.set_possessed()
	_add_player_controller()
	for area in areas.get_children():
		area.monitorable = false
		area.monitoring = false
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art


func ability_1():
	punching = true


# Triggered by animation player
func punch():
	if ability_target != null:
		ability_target.take_damage()
		ability_target.stop_ability_1()
	possessable.possess_btn.hide()


func _on_notice_area_entered(player_hurtbox: Area2D) -> void:
	player_in_notice_area = player_hurtbox.get_parent().get_parent()


func _on_notice_area_exited(_player_hurtbox: Area2D) -> void:
	player_in_notice_area = null


func _on_ability_range_area_entered(creature_hurtbox: Area2D) -> void:
	ability_target = creature_hurtbox.get_parent().get_parent()
	ability_1()


func _on_ability_range_area_exited(_creature_hurtbox: Area2D) -> void:
	ability_target = null
	possessable.possess_btn.hide()
	punching = false
