extends GroundState
## Crouch before leaving the ground. Jump still held at the end = full hop, released = short hop.


func tick() -> void:
	var f := fighter
	f.apply_gravity()
	if f.state_frame < f.data.jump_squat_frames:
		return
	var height := f.data.full_hop_height if f.intent.jump_held else f.data.short_hop_height
	f.velocity.y = f.jump_velocity(height)
	f.air_drift()
	f.change_state(&"Airborne")
