extends Controller

const RUN_SPEED := 450

@onready var creature: Creature = get_parent()

var _losing_movement := false
var _is_jumping := false
var _is_running := false
var _is_moving := false
var _ability_1_enabled := false


func _ready():
	creature.died.connect(finish_movement_then_queue_free)
	creature.enable_ability_1.connect(_enable_ability_1)
	creature.disable_ability_1.connect(_disable_ability_1)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ability_1"):
		if _ability_1_enabled:
			_handle_ability_1()
			_disable_ability_1()


func _physics_process(delta):
	creature.direction = Input.get_axis("left", "right")
		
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
	_is_running = creature.direction != 0.0

	creature.velocity.x = creature.direction * RUN_SPEED


func _handle_jump():
	if Input.is_action_just_pressed("jump") and creature.is_on_floor():
		creature.velocity.y = JUMP_VELOCITY
		_is_jumping = true


func _enable_ability_1():
	_ability_1_enabled = true
	
	
func _disable_ability_1():
	_ability_1_enabled = false
	

func _handle_ability_1(): #B
	creature.ability_1()
	

func _handle_ability_2(): #LT
	creature.ability_2()
	

func finish_movement_then_queue_free() -> void:
	_losing_movement = true
