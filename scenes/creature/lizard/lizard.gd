extends Creature

const GRAVITY := 4000
const JUMP_VELOCITY := -1300
const MAX_FALL_SPEED := 2000.0
const HOLD_UNPOSSESS_SECONDS = 3
const RUN_SPEED := 200

# Advance expression variables for animation tree
@export var running = false
@export var attacking = false

@onready var movement_timer: Timer = get_node("Timers/MovementTimer")
@onready var possessable: Node2D = get_node("Possessable")
@onready var sprite = get_node("AnimatedSprite2D")
@onready var areas = get_node("Areas")

var ability_target

func _ready() -> void:
	movement_timer.wait_time = [2, 3, 4].pick_random()


func _physics_process(delta: float) -> void:
	if direction < 0:
		sprite.flip_h = true
		areas.scale.x = -1
	elif direction > 0:
		sprite.flip_h = false
		areas.scale.x = 1
		

	if ability_target != null and ability_target.dodged:
		velocity = Vector2i.ZERO
		
	if not possessable.is_possessed:
		ai_y_movement(delta)
		ai_x_movement()
		
		move_and_slide()


func ai_y_movement(delta):
	# apply gravity
	if not is_on_floor():
		velocity.y += -GRAVITY * delta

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
		if not attacking:
			movement_timer.stop()
			running = false
			await get_tree().create_timer([2, 3, 4].pick_random()).timeout
			movement_timer.start()
			running = true
			direction = [1, -1].pick_random()
			movement_timer.wait_time = [2, 3, 4].pick_random()


func ability_1():
	attacking = true
	

func lick():
	if ability_target != null:
		ability_target.take_damage()
		ability_target.stop_ability_1()
	possessable.possess_btn.hide()
	
	
func stop_ability_1():
	attacking = false


func _on_ability_range_area_entered(creature_hurtbox: Area2D) -> void:
	ability_target = creature_hurtbox.get_parent().get_parent()
	running = false
	ability_1()


func _on_ability_range_area_exited(_creature_hurtbox: Area2D) -> void:
	ability_target = null
	possessable.possess_btn.hide()
	stop_ability_1()
