extends Controller

const RUN_SPEED := 450

@export var knockback_force := 400.0

@onready var creature := get_parent()

var _losing_movement := false
var _is_jumping := false
var _is_running := false
var _is_moving := false


func _ready():
	creature.died.connect(finish_movement_then_queue_free)

	
func _physics_process(delta):
	direction = Input.get_axis("left", "right")
	Globals.player_pos = creature.global_position
	
	# Handle facing direction - TODO get animation to handle
	if direction < 0:
		creature.sprite.flip_h = true
	elif direction > 0:
		creature.sprite.flip_h = false
		
		
	_handle_y_movement(delta)
	
	if _losing_movement:
		if creature.velocity.y == 0.0:
			queue_free()
	else:
		_handle_x_movement()
		_handle_jump()

	creature.move_and_slide()


func _handle_y_movement(delta):
	# apply gravity
	if not creature.is_on_floor():
		creature.velocity.y += GRAVITY * delta
	else:
		if _is_jumping:
			_is_jumping = false
			
	# clamp fall speed
	if creature.velocity.y > MAX_FALL_SPEED:
		creature.velocity.y = MAX_FALL_SPEED


func _handle_x_movement():
	_is_moving = abs(creature.get_position_delta().x) >= 0.5 or abs(creature.get_position_delta().y) >= 0.5
	_is_running = direction != 0.0

	creature.velocity.x = direction * RUN_SPEED


func _handle_jump():
	if Input.is_action_just_pressed("jump") and creature.is_on_floor() and Globals.player_control:
		creature.velocity.y = JUMP_VELOCITY
		_is_jumping = true


func _handle_ability_1(): #B
	pass
	

func _handle_ability_2(): #LT
	pass
	

func finish_movement_then_queue_free() -> void:
	_losing_movement = true
