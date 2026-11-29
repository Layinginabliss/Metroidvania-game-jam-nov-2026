extends AnimationPlayer


# restart true plays from the start even if already playing
func play_or_restart(animation_name: String, restart: bool = false) -> void:
	if has_animation(animation_name):
		if restart:
			stop()
		play(animation_name)
