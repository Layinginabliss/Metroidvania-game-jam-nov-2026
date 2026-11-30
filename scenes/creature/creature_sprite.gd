extends AnimatedSprite2D


const FLICKER_MIN_ALPHA := 0.25
const FLICKER_STEP_TIME := 0.08

var flicker_tween: Tween = null

func trigger_hit_flicker():
	_start_hit_flicker()
	await get_tree().create_timer(1).timeout
	_stop_hit_flicker()
