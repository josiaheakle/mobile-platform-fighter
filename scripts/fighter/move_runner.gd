class_name MoveRunner
extends RefCounted
## Plays one MoveData: counts its frames, says which phase it is in, and remembers who it hit.

enum Phase { NONE, STARTUP, ACTIVE, RECOVERY }

var move: MoveData
var frame := 0
## Each use of a move hits a target at most once.
var hit_targets: Array[Fighter] = []


func start(new_move: MoveData) -> void:
	move = new_move
	frame = 1
	hit_targets.clear()


func stop() -> void:
	move = null
	frame = 0


func advance() -> void:
	frame += 1


func finished() -> bool:
	return move == null or frame > move.total_frames()


func phase() -> Phase:
	if finished():
		return Phase.NONE
	if frame <= move.startup:
		return Phase.STARTUP
	if frame <= move.startup + move.active:
		return Phase.ACTIVE
	return Phase.RECOVERY


func is_active() -> bool:
	return phase() == Phase.ACTIVE


func can_cancel() -> bool:
	return move != null and move.cancel_from > 0 and frame >= move.cancel_from


func describe() -> String:
	if move == null:
		return "-"
	return "%s %d/%d/%d · frame %d (%s)" % [
		move.resource_path.get_file().get_basename(),
		move.startup, move.active, move.recovery, frame,
		Phase.keys()[phase()].to_lower(),
	]
