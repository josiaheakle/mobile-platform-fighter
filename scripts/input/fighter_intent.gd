class_name FighterIntent
extends RefCounted
## What a fighter wants to do this tick. Intent sources write it, the fighter reads it.
## Presses stay buffered for a few ticks until the fighter consumes them or they expire.

## Joystick, -1..1 per axis, deadzone already applied. +y is down.
var move := Vector2.ZERO
var jump_held := false
## Down held past the hold threshold (drop through platforms).
var down_held := false

# Frames left on each buffered press. 0 = not pressed.
var _jump := 0
var _fast_fall := 0
var _dash := 0
## World direction of the buffered dash: -1 left, 1 right.
var _dash_dir := 0
## For the debug readout: ticks since each kind of press last arrived. Presses are usually
## consumed the tick they arrive, so the buffers alone almost always read 0.
var _since: Dictionary[StringName, int] = {&"jump": -1, &"fast-fall": -1, &"dash": -1}


## Called once per tick before any source writes. Clears held values and ages buffered presses.
func begin_tick() -> void:
	move = Vector2.ZERO
	jump_held = false
	down_held = false
	_jump = maxi(_jump - 1, 0)
	_fast_fall = maxi(_fast_fall - 1, 0)
	_dash = maxi(_dash - 1, 0)
	for press in _since:
		if _since[press] >= 0:
			_since[press] += 1


## Several sources can write the same intent. The strongest stick wins.
func add_move(value: Vector2) -> void:
	if value.length() > move.length():
		move = value


func press_jump(buffer_frames: int) -> void:
	_jump = buffer_frames
	_since[&"jump"] = 0


func press_fast_fall(buffer_frames: int) -> void:
	_fast_fall = buffer_frames
	_since[&"fast-fall"] = 0


func press_dash(dir: int, buffer_frames: int) -> void:
	_dash = buffer_frames
	_dash_dir = dir
	_since[&"dash"] = 0


func consume_jump() -> bool:
	var pressed := _jump > 0
	_jump = 0
	return pressed


func consume_fast_fall() -> bool:
	var pressed := _fast_fall > 0
	_fast_fall = 0
	return pressed


## Returns the dash direction (-1 or 1), or 0 if no dash is buffered.
func consume_dash() -> int:
	var dir := _dash_dir if _dash > 0 else 0
	_dash = 0
	return dir


func describe() -> String:
	var last := PackedStringArray()
	for press in _since:
		var age := _since[press]
		last.append("%s %s" % [press, "-" if age < 0 else "%.1fs ago" % (age / 60.0)])
	return "move (%.2f, %.2f)  jump %s  down %s\nlast press: %s\nwaiting in buffer: jump %d  fast-fall %d  dash %d" % [
		move.x, move.y,
		"held" if jump_held else "-",
		"held" if down_held else "-",
		"   ".join(last),
		_jump, _fast_fall, _dash,
	]
