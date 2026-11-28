extends Movement

@export var knockback_force := 400.0

const RUN_SPEED := 450

# physics
const GRAVITY := 4000
const JUMP_VELOCITY := -1300
const MAX_FALL_SPEED := 2000.0 

@onready var creature := get_parent()

var direction: float
var _can_move := true
var _losing_movement := false
var _is_jumping := false
var _is_running := false
var _is_moving := false


func _ready():
	creature.died.connect(finish_movement_then_queue_free)

	
func _physics_process(_delta):
	direction = Input.get_axis("left", "right")
	Globals.player_pos = creature.global_position	
	
	# apply gravity
	if not creature.is_on_floor():
		creature.velocity.y += GRAVITY * _delta
	else:
		if _is_jumping:
			_is_jumping = false
			
	# clamp fall speed
	if creature.velocity.y > MAX_FALL_SPEED:
		creature.velocity.y = MAX_FALL_SPEED
	
	# stop all movement of can't move
	if not _can_move:
		creature.velocity = Vector2.ZERO
	
	
	if _losing_movement:
		if creature.velocity.y == 0.0:
			queue_free()
	else:
		# run detection
		_is_moving = abs(creature.get_position_delta().x) >= 0.5 or abs(creature.get_position_delta().y) >= 0.5
		_is_running = direction != 0.0

		creature.velocity.x = direction * RUN_SPEED

		# jump input
		if Input.is_action_just_pressed("jump") and creature.is_on_floor() and Globals.player_control:
			creature.velocity.y = JUMP_VELOCITY
			_is_jumping = true

	creature.move_and_slide()
	

func finish_movement_then_queue_free() -> void:
	_losing_movement = true
