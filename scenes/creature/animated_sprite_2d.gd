extends AnimatedSprite2D



func flash(color: Color):
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(self, "modulate", color, 0.1)
	tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	tween.tween_property(self, "modulate",color, 0.1)
