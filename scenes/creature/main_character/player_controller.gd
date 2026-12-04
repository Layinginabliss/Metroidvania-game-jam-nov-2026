extends Node

const JUMP_VELOCITY := -1300
const MAX_FALL_SPEED := 2000.0 


@onready var creature: Creature = get_parent()

var _losing_movement := false
var _is_jumping := false
var _ability_1_enabled := false

func _ready():
	creature.died.connect(finish_movement_then_queue_free)



func _physics_process(delta):
	creature.direction = Input.get_axis("left", "right")
	
	if not creature.overriding_movement:
		if _losing_movement:
			if creature.velocity.y == 0.0:
				queue_free()
		else:
			_handle_ability_1()
			_handle_ability_2()
			_handle_y_movement(delta)
			_handle_x_movement()
			_handle_jump()
	
	creature.move_and_slide()


func _handle_y_movement(delta):
	# apply gravity
	if not creature.is_on_floor():
		creature.velocity.y += Globals.GRAVITY * delta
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
		creature.ability_1()


func _handle_ability_2(): #LT
	if Input.is_action_just_pressed("ability_2"):
		creature.ability_2()


func finish_movement_then_queue_free() -> void:
	_losing_movement = true
