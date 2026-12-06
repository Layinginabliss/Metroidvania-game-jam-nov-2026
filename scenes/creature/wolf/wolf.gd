extends Creature


const WEIGHT = 2
const JUMP_VELOCITY := -1700
const MAX_FALL_SPEED := 2000.0
const HOLD_UNPOSSESS_SECONDS = 3
const RUN_SPEED := 500
const ATTACK_VELOCITY = 1200
const IDLE_TIME = 4

# Advance expression variables for animation tree
@export var running = false
@export var attacking = false

@onready var movement_timer: Timer = get_node("Timers/MovementTimer")
@onready var possessable: Node2D = get_node("Possessable")
@onready var areas = get_node("Areas")
@onready var sprite = get_node("AnimatedSprite2D")
@onready var ability_range = get_node("Areas/AbilityRange")

var ability_target: CharacterBody2D
var pouncing := false

func _ready() -> void:
	movement_timer.wait_time = [2, 3, 4].pick_random()
	direction = 1


func _physics_process(delta: float) -> void:
	if direction < 0:
		sprite.flip_h = true
		areas.scale.x = -1
	elif direction > 0:
		sprite.flip_h = false
		areas.scale.x = 1
		

	if not possessable.is_possessed:
		ai_y_movement(delta)
		
		if not ability_in_progress:
			ai_x_movement()

		else:
			if attacking:
				if not is_on_floor(): # pouncing
					velocity.x =  lerp(velocity.x, 0.0, delta)
					pouncing = true
				
				if is_on_floor() and pouncing:
					pouncing = false
					attacking = false
					ability_in_progress = false
					deactivate_ability_range()
				

	move_and_slide()


func ai_y_movement(delta):
	# apply gravity
	if not is_on_floor():
		velocity.y += Globals.GRAVITY * WEIGHT * delta

	# clamp fall speed
	if velocity.y > MAX_FALL_SPEED:
		velocity.y = MAX_FALL_SPEED
		

func ai_x_movement():
	if running:
		velocity.x = direction * RUN_SPEED
	else:
		velocity.x = 0.0

# Handle possession
func become_possessed():
	possessable.set_possessed()
	_add_player_controller()
	for area in areas.get_children():
		area.monitorable = false
		area.monitoring = false
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art


func _on_movement_timer_timeout() -> void:
	if not possessable.is_possessed:
		if not ability_in_progress:
			movement_timer.stop()
			running = false
			await get_tree().create_timer(IDLE_TIME).timeout
			movement_timer.start()
			running = true
			direction = [1, -1].pick_random()
			movement_timer.wait_time = [2, 3, 4].pick_random()


func ability_1():
	pounce()


func pounce():
	velocity.y = JUMP_VELOCITY
	velocity.x = ATTACK_VELOCITY * direction
	activate_ability_range()


func activate_ability_range():
	ability_range.monitoring = true
	ability_range.monitorable = true


func deactivate_ability_range():
	ability_range.monitoring = false
	ability_range.monitorable = false


func _on_ability_range_area_entered(creature_hurtbox: Area2D) -> void:
	ability_target = creature_hurtbox.get_parent().get_parent()
	ability_target.take_damage()
	possessable.possess_btn.hide()


func _on_notice_area_area_entered(area: Area2D) -> void:
	attacking = true
	ability_in_progress = true
