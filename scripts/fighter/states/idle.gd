extends GroundState


func tick() -> void:
	if ground_options():
		return
	if fighter.intent.move.x != 0.0:
		fighter.change_state(&"Walk")
		return
	fighter.ground_move(0.0)
	fighter.apply_gravity()
