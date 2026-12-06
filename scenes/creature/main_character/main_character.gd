extends Creature

# Advance expression variables for animation tree
@export var dodging := false
@export var running := false
@export var hurt := false
@export var possessing := false
@export var heal := false
@export var sliding := false
# --- #

@onready var areas = get_node("Areas")
@onready var sprite = get_node("AnimatedSprite2D")
@onready var hurtbox: Area2D = get_node("Areas/Hurtbox")
@onready var dodge_btn = get_node("DodgeButton")
@onready var dodge_timer = get_node("Timers/DodgeTimer")


const SLIDE_SPEED := 900
const SLIDE_STOP_VELOCITY := 400
const RUN_SPEED := 450
const JUMP_VELOCITY := -1300
const MAX_FALL_SPEED := 2000.0 

var dodged_target: CharacterBody2D
var losing_movement := false
var dodge_enabled_against = {}

signal has_possession_of(target_creature)
signal dodged(creature: CharacterBody2D)


func _ready() -> void:
	died.connect(finish_movement_then_queue_free)
	
	if Globals.player_pos:
		global_position = Globals.player_pos

	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("possess"):
		if dodging and dodged_target != null:
			possess_creature()
			dodging = false
			dodged_target = null
	
	elif event.is_action_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	elif event.is_action_pressed("ability_1"):
		ability_1()

	elif Input.is_action_just_pressed("ability_2"):
		ability_2()


func _physics_process(delta: float) -> void:
	if ability_in_progress: #player controller controls movement, unless an ability overrides it
		if sliding:
			_handle_slide_movement(delta)
			
		elif dodging:
			_handle_dodge_movement(delta)
	else:
		if losing_movement:
			if velocity.y == 0.0:
				queue_free()
		else:
			_handle_y_movement(delta)
			_handle_x_movement()
		
		if direction < 0:
			sprite.flip_h = true
		elif direction > 0:
			sprite.flip_h = false
		
		if velocity == Vector2.ZERO:
			running = false
		else:
			running = true
	
	move_and_slide()


func _handle_slide_movement(delta):
	if not is_on_floor():
		velocity.y += Globals.GRAVITY * delta
	
	velocity.x = lerp(velocity.x, 0.0, delta)
		
	if abs(velocity.x) < SLIDE_STOP_VELOCITY:
		stop_sliding()


func _handle_dodge_movement(_delta):
	velocity = Vector2.ZERO
	running = false
	

func _handle_y_movement(delta):
	# apply gravity
	if not is_on_floor():
		velocity.y += Globals.GRAVITY * delta
			
	# clamp fall speed
	if velocity.y > MAX_FALL_SPEED:
		velocity.y = MAX_FALL_SPEED


func _handle_x_movement():
	velocity.x = direction * RUN_SPEED


# Possession logic
func possess_creature():
	possessing = true
	get_node('PlayerController').finish_movement_then_queue_free()
	dodged_target.become_possessed()
	
	has_possession_of.emit(dodged_target) # To change camera
	
	dodged_target = null
	
	for area in areas.get_children():
		area.monitoring = false
		area.monitorable = false


# Return from possession logic
func unpossess_creature():
	possessing = false
	_add_player_controller()
	has_possession_of.emit(null)
	hurtbox.monitoring = true
	hurtbox.monitorable = true


func take_damage():
	hurt = true
	Globals.player_health -= 1
	await get_tree().create_timer(0.1).timeout #wait for animation tree to finish. There's probably a better way though
	hurt = false
	stop_dodging()

	
# health component
func gain_health():
	if Globals.player_health < Globals.HEALTH_MAX:
		Globals.player_health += 1
		heal = true
		await get_tree().create_timer(0.1).timeout #wait for animation tree to finish. There's probably a better way though
		heal = false


func ability_1():
	dodge()
	

func ability_2():
	slide()


func stop_dodging():
	dodging = false
	ability_in_progress = false
	dodged_target = null
	hurtbox.set_collision_layer_value(2, true)


func stop_sliding():
	sliding = false
	velocity = Vector2.ZERO
	ability_in_progress = false
	
	
func dodge():
	if not dodge_enabled_against.values().all(func(v): return v == false):
		for target in dodge_enabled_against:
			if not dodging:
				if dodge_enabled_against[target] == true:
					dodged.emit(target)
					dodged_target = target
					dodging = true
					ability_in_progress = true
					dodge_timer.start()
					hurtbox.set_collision_layer_value(2, false)


func slide():
	if not sliding:
		sliding = true
		velocity.x = SLIDE_SPEED * direction
		ability_in_progress = true
	

func enable_dodge_against(enemy: CharacterBody2D):
	dodge_enabled_against[enemy] = true
	dodge_btn.show()

	
func disable_dodge_against(enemy: CharacterBody2D):
	dodging = false
	
	dodge_enabled_against[enemy] = false

	var nobody_enabled = true
	for creature_enabled in dodge_enabled_against.values():
		if creature_enabled == true:
			nobody_enabled = false

	if nobody_enabled:
		dodge_btn.hide()

	
func _on_hurtbox_area_entered(area: Area2D) -> void:
	enable_dodge_against(area.get_parent().get_parent())


func _on_hurtbox_area_exited(area: Area2D) -> void:
	disable_dodge_against(area.get_parent().get_parent())


func _on_dodge_timer_timeout() -> void:
	stop_dodging()
	

func finish_movement_then_queue_free() -> void:
	losing_movement = true
