extends GroundState
## Landing lag. The fighter slides to a stop and can't act until it ends.
## Presses made during it stay buffered, so a jump can come out on the first free frame.


func tick() -> void:
	fighter.ground_move(0.0)
	fighter.apply_gravity()
	if fighter.state_frame >= fighter.data.landing_frames:
		fighter.change_state(&"Idle")
