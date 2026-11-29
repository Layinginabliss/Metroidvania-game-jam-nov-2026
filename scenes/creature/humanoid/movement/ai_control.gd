extends Movement

const RUN_SPEED := 300

var AI_CONTROL: PackedScene = preload("res://scenes/creature/humanoid/movement/ai_control.tscn")

@onready var creature: CharacterBody2D = get_parent()

@export var player: CharacterBody2D
@export var is_chasing := false


func _physics_process(delta):
	_handle_y_movement(delta)	
	_handle_x_movement()
	creature.move_and_slide()


func _handle_y_movement(delta):
	# apply gravity
	if not creature.is_on_floor():
		creature.velocity.y += GRAVITY * delta

	# clamp fall speed
	if creature.velocity.y > MAX_FALL_SPEED:
		creature.velocity.y = MAX_FALL_SPEED
		

func _handle_x_movement():
	# chasing
	if is_chasing and player != null:
		direction = signf(player.global_position.x - creature.global_position.x)
		creature.velocity.x = direction * RUN_SPEED
	
