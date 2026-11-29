extends "res://scenes/creature/creature.gd"

@onready var sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var anim: AnimationPlayer = get_node("AnimationPlayer")
@onready var possessable_area: Area2D = get_node("Possessable")

var attacking := false


func get_possessed():
	var control = get_controller_node()
	
	if control:
		control.queue_free()
	
	add_player_control()
	_disable_possession_area()
	sprite.modulate = Color.DEEP_PINK # TODO Remove once we do proper art


func _disable_possession_area():
	possessable_area.monitorable = false
	possessable_area.monitoring = false


func _on_notice_area_area_entered(area: Area2D) -> void:
	_start_chase(area.get_parent())
	

func _start_chase(player: CharacterBody2D):
	anim.play_or_restart('charge')
	
	var control = get_controller_node()
	
	if control:
		control.player = player
		control.is_chasing = true
	
	
func get_controller_node():
	var control = get_node_or_null('PlayerController')
	control = get_node_or_null('HumanoidAiController') if control == null else control
	return control
