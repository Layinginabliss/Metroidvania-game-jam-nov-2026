extends Controller

@onready var creature: Creature = get_parent()

var _losing_movement := false
var _is_jumping := false
var _ability_1_enabled := false


func _ready():
	creature.died.connect(finish_movement_then_queue_free)



func _physics_process(delta):
	creature.direction = Input.get_axis("left", "right")
		
	_handle_y_movement(delta)
	
	if _losing_movement:
		if creature.velocity.y == 0.0:
			queue_free()
	else:
		_handle_ability_1()
		_handle_ability_2()
		
		if not creature.overriding_movement:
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
	creature.velocity.x = creature.direction * creature.RUN_SPEED


func _handle_jump():
	if Input.is_action_just_pressed("jump") and creature.is_on_floor():
		creature.velocity.y = JUMP_VELOCITY
		_is_jumping = true


func _handle_ability_1():
	if Input.is_action_just_pressed("ability_1"):
		if not creature.ability_1_enabled_against.values().all(func(v): return v == false):
			for target in creature.ability_1_enabled_against:
				creature.ability_1(target)


func _handle_ability_2(): #LT
	if Input.is_action_just_pressed("ability_2"):
		creature.ability_2(null)


func finish_movement_then_queue_free() -> void:
	_losing_movement = true
