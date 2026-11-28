extends GroundState
## Entered by a dash. Runs at full speed while the stick stays held the same way.


func tick() -> void:
	if ground_options():
		return
	var x := fighter.intent.move.x
	if x == 0.0:
		fighter.change_state(&"Idle")
		return
	if signf(x) != fighter.facing:
		fighter.change_state(&"Walk")
		return
	fighter.ground_move(fighter.facing * fighter.data.run_speed)
	fighter.apply_gravity()
