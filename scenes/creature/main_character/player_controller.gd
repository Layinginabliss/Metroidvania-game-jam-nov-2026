extends Node

@onready var creature: Creature = get_parent()


func _physics_process(delta):
	creature.direction = Input.get_axis("left", "right")
