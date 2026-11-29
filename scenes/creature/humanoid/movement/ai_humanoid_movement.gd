extends Movement

const RUN_SPEED := 300

var AI_HUMANOID_MOVEMENT_SCENE: PackedScene = preload("res://scenes/creature/humanoid/movement/ai_humanoid_movement.tscn")

@onready var creature: CharacterBody2D = get_parent()

@export var player: CharacterBody2D
@export var is_chasing := false


func _physics_process(_delta):
	# apply gravity
	if not creature.is_on_floor():
		creature.velocity.y += GRAVITY * _delta

			
	# clamp fall speed
	if creature.velocity.y > MAX_FALL_SPEED:
		creature.velocity.y = MAX_FALL_SPEED
		
	# chasing
	if is_chasing and player != null:
		direction = signf(player.global_position.x - creature.global_position.x)
		creature.velocity.x = direction * RUN_SPEED
	
	creature.move_and_slide()
