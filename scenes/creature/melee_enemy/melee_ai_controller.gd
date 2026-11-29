extends Controller

const RUN_SPEED := 300
const ATTACK_DELAY_SECONDS := 1

@onready var creature: CharacterBody2D = get_parent()
@onready var ability_trigger_range = get_node("AbilityTriggerRange")

var _player: CharacterBody2D
var _player_noticed := false
var _player_in_ability_range :=  false
var _ability_processing := false


func _ready() -> void:
	creature.player_noticed.connect(_set_player_noticed)
	creature.player_in_ability_range.connect(_set_player_in_ability_range)


func _physics_process(delta):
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
	if _player_noticed and not _player_in_ability_range and not _ability_processing:
		var distance_diff = _player.global_position.x - creature.global_position.x
		creature.direction = signf(distance_diff)

		if abs(distance_diff) < 10:
			creature.velocity.x = 0
		else:
			creature.velocity.x = creature.direction * RUN_SPEED
	else:
		creature.velocity.x = 0.0
		

func _choose_ability():
	if _player_in_ability_range:
		_do_ability_1()


func _do_ability_1():
	_ability_processing = true
	await creature.ability_1()
	_ability_processing = false
	

func _do_ability_2():
	pass


func _set_player_noticed(player: CharacterBody2D) -> void:
	_player = player
	
	if player == null:
		_player_noticed = false
	else:
		_player_noticed = true


func _set_player_in_ability_range(in_range: bool) -> void:
	_player_in_ability_range = in_range
	_choose_ability()
