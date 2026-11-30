extends Creature

# Advance expression variables for animation tree
@export var dodging := false
@export var running := false
@export var hurt := false
@export var die := false
@export var possessing := false
#

@onready var areas = get_node("Areas")
@onready var sprite = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")
@onready var possession_area := get_node("Areas/PossessionArea")
@onready var hurtbox := get_node("Areas/Hurtbox")
@onready var dodge_btn = get_node("DodgeButton")

var possession_target: CharacterBody2D

signal has_possession_of(target_creature)
signal dodged(creature: CharacterBody2D)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("possess"):
		if dodging:
			possess_creature()
			dodging = false
			die = true


func _physics_process(_delta: float) -> void:
	if direction < 0:
		sprite.flip_h = true
	elif direction > 0:
		sprite.flip_h = false


# Possession logic
func possess_creature():
	possessing = true
	get_node('PlayerController').finish_movement_then_queue_free()
	possession_target.become_possessed()
	
	has_possession_of.emit(possession_target) # To change camera
	
	possession_target = null
	
	for area in areas.get_children():
		area.monitoring = false
		area.monitorable = false


# Return from possession logic
func unpossess_creature():
	possessing = false
	_add_player_controller()
	has_possession_of.emit(null)
	possession_area.monitoring = true
	hurtbox.monitoring = true
	possession_area.monitorable = true
	hurtbox.monitorable = true


func _on_possession_area_entered(area: Area2D) -> void:
	possession_target = area.creature


func _on_possession_area_exited(_area: Area2D) -> void:
	possession_target = null


func take_damage():
	hurt = true
	Globals.player_health -= 1
	await get_tree().create_timer(0.1).timeout #wait for animation tree to finish. There's probably a better way though
	hurt = false

	
# health component
func heal():
	if Globals.player_health < Globals.HEALTH_MAX:
		$Sounds/HealthSound.play()
		Globals.player_health += 1

# Triggered by player controller
func ability_1(target: CharacterBody2D):
	if not dodging:
		dodged.emit(target)
		dodging = true # guard when being attacked by multiple enemies


func enable_dodge_against(enemy: CharacterBody2D):
	ability_1_enabled_against.append(enemy)
	dodge_btn.show()

	
func disable_dodge_against(enemy: CharacterBody2D):
	dodging = false
	
	# enemy may have been removed earlier by dodge or player leaving ability area
	var enemy_found_i = ability_1_enabled_against.find(enemy)
	if enemy_found_i > -1:
		ability_1_enabled_against.remove_at(enemy_found_i)
	
	if ability_1_enabled_against.is_empty():
		dodge_btn.hide()


func _on_hurtbox_area_entered(enemy_area: Area2D) -> void:
	enable_dodge_against(enemy_area.get_parent().get_parent())


func _on_hurtbox_area_exited(enemy_area: Area2D) -> void:
	disable_dodge_against(enemy_area.get_parent().get_parent())
