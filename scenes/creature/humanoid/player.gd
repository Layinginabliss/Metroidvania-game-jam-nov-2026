extends "res://scenes/creature/creature.gd"

@onready var anim: AnimationPlayer = get_node("AnimationPlayer")

func _ready() -> void:
	sprite = get_node("AnimatedSprite2D")
	movement = get_node('PlayerHumanoidMovement')
	movement_scene = PLAYER_HUMANOID_MOVEMENT_SCENE
	

func _physics_process(delta: float) -> void:
	# Check if player creature have a movement node. If not then we are possessing something
	movement = get_node_or_null('PlayerHumanoidMovement')

	if movement:
		if movement.direction <= 0:
			set_facing(Facing.LEFT)
		elif movement.direction > 0:
			set_facing(Facing.RIGHT)
	
	
	if not anim.current_animation == "crumple":
		if not is_on_floor():
			if velocity.y < 0:
				if anim.current_animation != "jump":
					play_or_restart("jump")
			else:
				if anim.current_animation != "fall":
					play_or_restart("fall")
		else:
			if velocity.x != 0:
				if anim.current_animation != "run":
					play_or_restart("run")
			else:
				if anim.current_animation != "idle":
					play_or_restart("idle")



func possess(target: CharacterBody2D):
	play_or_restart('crumple')
	# Remove movement node from self. Recreate it and add it to the target
	self.movement.finish_movement_then_queue_free()
	var new_movement_for_target = movement_scene.instantiate()
	target.switch_movement_node(new_movement_for_target)

# restart true plays from the start even if already playing

func set_facing(facing) -> void:
	if facing == Facing.LEFT:
		sprite.flip_h = true
		if areas:
			areas.scale.x = -1
	else:
		sprite.flip_h = false
		if areas:
			areas.scale.x = 1
			
			
func play_or_restart(animation_name: String, restart: bool = false) -> void:
	if anim.has_animation(animation_name):
		if restart:
			anim.stop()
		anim.play(animation_name)
