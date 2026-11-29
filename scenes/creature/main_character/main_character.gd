extends Creature

@onready var sprite = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")
@onready var possession_area := get_node("PossessionArea")
@onready var dodge_btn = get_node("DodgeButton")

var possession_target: CharacterBody2D
var dodged := false

signal has_possession_of(target_creature)
signal enable_ability_1
signal disable_ability_1

func _input(event: InputEvent) -> void:
	if dodged:
		if event.is_action_pressed("interact"):
			possess()
			dodged = false


func _physics_process(_delta: float) -> void:
	# Handle facing direction - TODO get animation to handle
	if direction < 0:
		sprite.flip_h = true
	elif direction > 0:
		sprite.flip_h = false
		
		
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

# Possession logic
func possess():
	anim.play_or_restart('crumple')

	get_node('PlayerController').finish_movement_then_queue_free()
	possession_target.become_possessed()
	
	has_possession_of.emit(possession_target)
	possession_target = null
	possession_area.monitoring = false
	possession_area.monitorable = false

	
func _on_possession_area_entered(area: Area2D) -> void:
	possession_target = area.creature


func _on_possession_area_exited(_area: Area2D) -> void:
	possession_target = null


# Return from possession logic
func resume_player_control():
	anim.play_or_restart('idle')
	_add_player_controller()
	has_possession_of.emit(null)
	possession_area.monitoring = true
	possession_area.monitorable = true


func take_damage():
	$Sounds/HitSound.play()
	anim.play_or_restart("hurt", true)
	sprite.trigger_hit_flicker()
	Globals.player_health -= 1
	
# health component
func heal():
	if Globals.player_health < Globals.HEALTH_MAX:
		$Sounds/HealthSound.play()
		Globals.player_health += 1


func ability_1():
	dodged = true


func enable_dodge(can_dodge: bool):
	if can_dodge:
		enable_ability_1.emit()
		dodge_btn.show()
	else:
		disable_ability_1.emit()
		dodge_btn.hide()
