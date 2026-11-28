class_name GroundState
extends FighterState
## Shared behaviour for states standing on the ground.


func after_move() -> void:
	if not fighter.is_on_floor():
		fighter.change_state(&"Airborne")


## The options every actionable ground state has: jump, attack, drop through, dash.
## Returns true if it changed state.
func ground_options() -> bool:
	var f := fighter
	if f.intent.consume_jump():
		f.change_state(&"JumpSquat")
		return true
	# Only the jab exists yet, so every attack direction gives the jab.
	if f.intent.consume_attack() != FighterIntent.Dir.NONE:
		f.start_attack(f.data.moves[&"jab"])
		return true
	if f.intent.down_held and f.on_platform:
		f.drop_through()
		f.change_state(&"Airborne")
		return true
	var dash := f.intent.consume_dash()
	if dash != 0:
		f.facing = dash
		f.velocity.x = dash * f.data.run_speed
		f.change_state(&"Run")
		return true
	return false
