extends Controller

const RUN_SPEED := 300
const ATTACK_DELAY_SECONDS := 1

var AI_CONTROLLER: PackedScene = preload("res://scenes/creature/melee_enemy/melee_ai_controller.tscn")

@onready var creature: CharacterBody2D = get_parent()
@onready var areas: Node2D = get_node("Areas")
@onready var ability_delay_timer: Timer = get_node("AbilityDelayTimer")

var _player: CharacterBody2D
var _player_noticed := false
var _player_in_range := false
var _ability_processing := false


func _physics_process(delta):
	# Handle facing direction - TODO get animation to handle
	if direction < 0:
		creature.sprite.flip_h = true
		areas.scale.x = -1
	elif direction > 0:
		creature.sprite.flip_h = false
		areas.scale.x = 1
		
	_handle_y_movement(delta)
	_handle_x_movement()
	
	creature.move_and_slide()


func _handle_y_movement(delta):
	# apply gravity
	if not creature.is_on_floor():
		creature.velocity.y += GRAVITY * delta

	# clamp fall speed
	if creature.velocity.y > MAX_FALL_SPEED:
		creature.velocity.y = MAX_FALL_SPEED
		

func _handle_x_movement():
	# chasing
	if _player_noticed and not _player_in_range and not _ability_processing:
		self.direction = signf(_player.global_position.x - creature.global_position.x)
		creature.velocity.x = direction * RUN_SPEED
	else:
		creature.velocity.x = 0.0
		

func _choose_ability():
	if _player_in_range:
		_handle_ability_1()


func _handle_ability_1(): #B
	_punch()
	
	
func _punch():
	ability_delay_timer.start()
	_ability_processing = true
	await ability_delay_timer.timeout
	_ability_processing = false
	
	$AttackSound.play()
	
	if _player_in_range:
		_player.take_damage()
	

func _handle_ability_2(): #LT
	pass


func _on_notice_area_area_entered(area: Area2D) -> void:
	_player_noticed = true
	_player = area.get_parent()


func _on_notice_area_area_exited(_area: Area2D) -> void:
	_player_noticed = false
	
	if not _player_in_range:
		_player = null


func _on_attack_range_area_entered(area: Area2D) -> void:
	_player_in_range = true
	_player = area.get_parent()
	
	_choose_ability()

	
func _on_attack_range_area_exited(_area: Area2D) -> void:
	_player_in_range = false
	
	if not _player_noticed:
		_player = null
