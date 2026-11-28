class_name DebugLabel
extends Label
## Temporary readout for tuning movement. The full debug overlay comes in milestone 2.

var fighter: Fighter


func _process(_delta: float) -> void:
	if fighter == null:
		return
	var f := fighter
	text = "FPS %d\n%s  frame %d\nvel (%.0f, %.0f)\nfloor %s  platform %s  air jumps %d  fast-fall %s\n%s" % [
		Engine.get_frames_per_second(),
		f.state_name, f.state_frame,
		f.velocity.x, f.velocity.y,
		_yes(f.is_on_floor()), _yes(f.on_platform), f.air_jumps_left, _yes(f.fast_falling),
		f.intent.describe(),
	]


func _yes(value: bool) -> String:
	return "yes" if value else "no"
