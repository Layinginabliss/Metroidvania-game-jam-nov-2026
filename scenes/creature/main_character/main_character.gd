extends Creature

# Advance expression variables for animation tree
@export var dodging := false
@export var running := false
@export var hurt := false
@export var die := false
@export var possessing := false
@export var heal := false
#

@onready var areas = get_node("Areas")
@onready var sprite = get_node("AnimatedSprite2D")
@onready var possession_area := get_node("Areas/PossessionArea")
@onready var hurtbox := get_node("Areas/Hurtbox")
@onready var dodge_btn = get_node("DodgeButton")

var possession_target: CharacterBody2D

signal has_possession_of(target_creature)
signal dodged(creature: CharacterBody2D)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		gain_health()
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

	if velocity == Vector2.ZERO:
		running = false
	else:
		running = true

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
	possession_target = area.get_parent().get_parent()


func _on_possession_area_exited(_area: Area2D) -> void:
	possession_target = null


func take_damage():
	hurt = true
	Globals.player_health -= 1
	await get_tree().create_timer(0.1).timeout #wait for animation tree to finish. There's probably a better way though
	hurt = false

	
# health component
func gain_health():
	if Globals.player_health < Globals.HEALTH_MAX:
		Globals.player_health += 1
		heal = true
		await get_tree().create_timer(0.1).timeout #wait for animation tree to finish. There's probably a better way though
		heal = false



# Triggered by player controller
func ability_1(target: CharacterBody2D):
	if not dodging:
		dodged.emit(target)
		dodging = true # guard when being attacked by multiple enemies


func stop_ability_1():
	dodging = false


func enable_ability_1_against(enemy: CharacterBody2D):
	ability_1_enabled_against[enemy] = true
	dodge_btn.show()

	
func disable_ability_1_against(enemy: CharacterBody2D):
	dodging = false
	
	ability_1_enabled_against[enemy] = false

	var nobody_enabled = true
	for creature_enabled in ability_1_enabled_against.values():
		if creature_enabled == true:
			nobody_enabled = false

	if nobody_enabled:
		dodge_btn.hide()


func _on_hurtbox_area_entered(area: Area2D) -> void:
	enable_ability_1_against(area.get_parent().get_parent())


func _on_hurtbox_area_exited(area: Area2D) -> void:
	disable_ability_1_against(area.get_parent().get_parent())
