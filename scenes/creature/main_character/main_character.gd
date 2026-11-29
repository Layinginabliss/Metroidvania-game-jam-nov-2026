extends "res://scenes/creature/creature.gd"

@onready var sprite = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")

var possession_target: CharacterBody2D

signal has_possession_of(target_creature)


func _physics_process(delta: float) -> void:
	# Handle possession input
	if Input.is_action_just_pressed("interact") and possession_target != null and Globals.player_control:
		_possess()

	# Animation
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
	get_node('PlayerControl').finish_movement_then_queue_free()
	possession_target.get_possessed()
	has_possession_of.emit(possession_target)
	possession_target = null


func _on_possession_area_entered(area: Area2D) -> void:
	possession_target = area.creature


func _on_possession_area_exited(_area: Area2D) -> void:
	possession_target = null
	

func take_damage():
	$Sounds/HitSound.play()
	anim.play_or_restart("hurt", true)
	sprite.start_hit_flicker()
	Globals.player_health -= 1
	
# health component
func heal():
	if Globals.player_health < Globals.HEALTH_MAX:
		$Sounds/HealthSound.play()
		Globals.player_health += 1
