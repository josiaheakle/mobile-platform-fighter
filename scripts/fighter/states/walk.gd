extends GroundState
## Speed follows how far the stick is pushed.


func tick() -> void:
	if ground_options():
		return
	var x := fighter.intent.move.x
	if x == 0.0:
		fighter.change_state(&"Idle")
		return
	fighter.facing = 1 if x > 0.0 else -1
	fighter.ground_move(x * fighter.data.walk_speed)
	fighter.apply_gravity()
