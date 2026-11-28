extends Area2D


@onready var creature := get_parent()
var possessable: CharacterBody2D = null
var enabled := true

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and possessable != null and enabled and Globals.player_control:
		creature.possess(possessable)
		enabled = false
		

func _on_area_entered(area: Area2D) -> void:
	possessable = area.creature


func _on_area_exited(area: Area2D) -> void:
	possessable = null
