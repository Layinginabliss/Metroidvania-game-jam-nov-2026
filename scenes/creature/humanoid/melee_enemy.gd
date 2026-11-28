extends "res://scenes/creature/creature.gd"

func _ready() -> void:
	sprite = get_node("AnimatedSprite2D")
	movement = get_node('AiHumanoidMovement')
	movement_scene = AI_HUMANOID_MOVEMENT_SCENE
