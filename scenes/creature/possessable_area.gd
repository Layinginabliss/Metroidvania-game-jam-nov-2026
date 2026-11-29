extends Area2D


@export var creature: CharacterBody2D
@onready var interact_button = get_node("Sprite2D")
	
	
func _on_area_entered(area: Area2D) -> void:
	interact_button.show()


func _on_area_exited(area: Area2D) -> void:
	interact_button.hide()
