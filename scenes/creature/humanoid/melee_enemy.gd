extends "res://scenes/creature/creature.gd"

@onready var sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")
@onready var possessable_area: Area2D = get_node("Possessable")

	
var attacking := false

func _physics_process(delta: float) -> void:
	# Sprite facing direction
	var movement = get_movement_node()
	if movement:
		if movement.direction < 0:
			_set_facing(Facing.LEFT)
		elif movement.direction > 0:
			_set_facing(Facing.RIGHT)
			

func get_possessed():
	var movement = get_movement_node()
	
	if movement:
		movement.queue_free()
	
	add_player_movement()
	_disable_possession_area()
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art


func _disable_possession_area():
	possessable_area.monitorable = false
	possessable_area.monitoring = false


func _on_notice_area_area_entered(area: Area2D) -> void:
	_start_chase(area.get_parent())
	

func _start_chase(player: CharacterBody2D):
	anim.play_or_restart('charge')
	
	var movement = get_movement_node()
	
	if movement:
		movement.player = player
		movement.is_chasing = true
	
	
func get_movement_node():
	var movement = get_node_or_null('PlayerHumanoidMovement')
	movement = get_node_or_null('AiHumanoidMovement') if movement == null else movement
	return movement
	
	
func _set_facing(facing) -> void:
	if facing == Facing.LEFT:
		sprite.flip_h = true
		if areas:
			areas.scale.x = -1
	else:
		sprite.flip_h = false
		if areas:
			areas.scale.x = 1
