extends FighterState
## Jumping, falling, double jump and fast-fall.


func tick() -> void:
	var f := fighter
	if f.air_jumps_left > 0 and f.intent.consume_jump():
		f.air_jumps_left -= 1
		f.fast_falling = false
		f.velocity.y = f.jump_velocity(f.data.double_jump_height)
	# Fast-fall only works once the fighter is falling. An early press stays buffered.
	elif f.velocity.y >= 0.0 and not f.fast_falling and f.intent.consume_fast_fall():
		f.fast_falling = true
	f.air_drift()
	f.apply_gravity()


func after_move() -> void:
	if fighter.is_on_floor() and fighter.velocity.y >= 0.0:
		fighter.change_state(&"Land")
