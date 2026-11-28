extends "res://scenes/creature/creature.gd"

const PLAYER_MOVEMENT_NODE = 'PlayerHumanoidMovement'
var PLAYER_HUMANOID_MOVEMENT_SCENE: PackedScene = preload("res://scenes/creature/humanoid/movement/player_humanoid_movement.tscn")

@onready var sprite = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")

var possession_target: CharacterBody2D

signal has_possession_of(target_creature)


func _physics_process(delta: float) -> void:
	# Check if player creature have a movement node. If not then we are possessing something
	var movement = get_node_or_null('PlayerHumanoidMovement')

	# Handle possession input
	if Input.is_action_just_pressed("interact") and possession_target != null and Globals.player_control:
		_possess()
	
	if movement:
		if movement.direction <= 0:
			set_facing(Facing.LEFT)
		elif movement.direction > 0:
			set_facing(Facing.RIGHT)
	
	
	if not anim.current_animation == "crumple":
		if not is_on_floor():
			if velocity.y < 0:
				if anim.current_animation != "jump":
					anim.play_or_restart("jump")
			else:
				if anim.current_animation != "fall":
					anim.play_or_restart("fall")
		else:
			if velocity.x != 0:
				if anim.current_animation != "run":
					anim.play_or_restart("run")
			else:
				if anim.current_animation != "idle":
					anim.play_or_restart("idle")


func _possess():
	anim.play_or_restart('crumple')
	# Remove movement node from self. Recreate it and add it to the target
	get_node(PLAYER_MOVEMENT_NODE).finish_movement_then_queue_free()
	var player_movement = PLAYER_HUMANOID_MOVEMENT_SCENE.instantiate()
	possession_target.get_possessed(player_movement)
	has_possession_of.emit(possession_target)
	possession_target = null



func set_facing(facing) -> void:
	if facing == Facing.LEFT:
		sprite.flip_h = true
		if areas:
			areas.scale.x = -1
	else:
		sprite.flip_h = false
		if areas:
			areas.scale.x = 1


func _on_possession_area_entered(area: Area2D) -> void:
	possession_target = area.creature


func _on_possession_area_exited(area: Area2D) -> void:
	possession_target = null
