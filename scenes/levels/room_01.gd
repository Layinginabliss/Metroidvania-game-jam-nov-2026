extends Node2D

signal screen_just_cleared

@export var night: bool = false
@onready var camera: Camera2D = get_node("Camera2D")

var player: Node2D = null

func _ready():
	# retrieve player dynamically using group membership
	player = get_tree().get_first_node_in_group("player") as Node2D
	camera.track_creature = player
	
	player.has_possession_of.connect(_on_possession)

	if player == null:
		printerr("No Player found in group 'player'!")
		return

	var spawn_name = Globals.next_spawn_point
	var direction = Globals.next_facing_direction

	if has_node("SpawnPoints/" + spawn_name):
		var marker = get_node("SpawnPoints/" + spawn_name)
		player.global_position = marker.global_position
	else:
		print("spawn marker not found: '%s'. using player’s scene position." % spawn_name)


func _on_possession(target_creature: CharacterBody2D):
	if target_creature == null:
		camera.track_creature = get_tree().get_first_node_in_group('player')
	else:
		camera.track_creature = target_creature
