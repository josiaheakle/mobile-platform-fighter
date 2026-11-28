extends GroundState
## A grounded move, played by the fighter's MoveRunner. The fighter slides to a stop meanwhile.


func tick() -> void:
	var f := fighter
	var runner := f.move_runner
	f.ground_move(0.0)
	f.apply_gravity()
	if runner.can_cancel() and f.intent.consume_attack() != FighterIntent.Dir.NONE:
		f.start_attack(runner.move)
		return
	runner.advance()
	if runner.finished():
		f.change_state(&"Idle")


func exit() -> void:
	fighter.move_runner.stop()
