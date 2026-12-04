extends Creature

# Advance expression variables for animation tree
@export var dodging := false
@export var running := false
@export var hurt := false
@export var die := false
@export var possessing := false
@export var heal := false
@export var sliding := false
# --- #

@onready var areas = get_node("Areas")
@onready var sprite = get_node("AnimatedSprite2D")
@onready var possession_area := get_node("Areas/PossessionArea")
@onready var hurtbox: Area2D = get_node("Areas/Hurtbox")
@onready var dodge_btn = get_node("DodgeButton")
@onready var dodge_timer = get_node("Timers/DodgeTimer")

const EASE_OUT_CURVE = 0.6
const SLIDE_SPEED := 900
const SLIDE_STOP_VELOCITY := 400

var possession_target: CharacterBody2D
var sliding_delta := 0.0
var sliding_direction: int

signal has_possession_of(target_creature)
signal dodged(creature: CharacterBody2D)


func _ready() -> void:
	if Globals.player_pos:
		global_position = Globals.player_pos

	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("possess"):
		if dodging:
			possess_creature()
			dodging = false
			die = true


func _physics_process(delta: float) -> void:
	if not overriding_movement: #player controller controls movement, unless an ability overrides it
		if direction < 0:
			sprite.flip_h = true
		elif direction > 0:
			sprite.flip_h = false
			
			
		if velocity == Vector2.ZERO:
			running = false
		else:
			running = true
	else:
		if sliding:
			if not is_on_floor():
				velocity.y += Globals.GRAVITY * delta
			sliding_delta += delta
			velocity.x = (1 - ease(sliding_delta, EASE_OUT_CURVE)) * SLIDE_SPEED  * sliding_direction
			
			if abs(velocity.x) < SLIDE_STOP_VELOCITY:
				stop_ability_2()
		
		elif dodging:
			velocity = Vector2.ZERO
			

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
func ability_1():
	dodge()


func stop_ability_1():
	dodging = false
	overriding_movement = false
	hurtbox.set_collision_layer_value(2, true)
	
	
func dodge():
	if not ability_1_enabled_against.values().all(func(v): return v == false):
		for target in ability_1_enabled_against:
			if not dodging:
				dodged.emit(target)
				dodging = true
				overriding_movement = true
				dodge_timer.start()
				hurtbox.set_collision_layer_value(2, false)

	
func ability_2():
	slide()
		
		
func stop_ability_2():
	sliding = false
	velocity = Vector2.ZERO
	overriding_movement = false
	sliding_delta = 0.0
	

func slide():
	if not sliding:
		sliding = true
		velocity = Vector2.ZERO
		overriding_movement = true
		sliding_direction = direction
	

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


func _on_dodge_timer_timeout() -> void:
	stop_ability_1()
