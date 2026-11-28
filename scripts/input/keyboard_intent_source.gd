class_name KeyboardIntentSource
extends IntentSource
## A/D move (double-tap to dash), W or Space jump, S down (press to fast-fall, hold to drop),
## J attack (neutral only until the directional attacks exist).

const KEYS: Array[Key] = [KEY_A, KEY_D, KEY_W, KEY_SPACE, KEY_S, KEY_J]

var _tick := 0
var _was_down: Dictionary[Key, bool] = {}
var _last_tap: Dictionary[Key, int] = {KEY_A: -1000, KEY_D: -1000}


func write(intent: FighterIntent, _facing: int) -> void:
	_tick += 1
	var down: Dictionary[Key, bool] = {}
	var just: Dictionary[Key, bool] = {}
	for key in KEYS:
		down[key] = Input.is_physical_key_pressed(key)
		just[key] = down[key] and not _was_down.get(key, false)
	_was_down = down

	var x := float(down[KEY_D]) - float(down[KEY_A])
	var y := float(down[KEY_S])
	intent.add_move(Vector2(x, y))

	if just[KEY_W] or just[KEY_SPACE]:
		intent.press_jump(tuning.buffer_frames)
	if down[KEY_W] or down[KEY_SPACE]:
		intent.jump_held = true

	if just[KEY_J]:
		intent.press_attack(FighterIntent.Dir.NEUTRAL, tuning.buffer_frames)

	if just[KEY_S]:
		intent.press_fast_fall(tuning.buffer_frames)
	if down[KEY_S]:
		intent.down_held = true

	for key: Key in [KEY_A, KEY_D]:
		if not just[key]:
			continue
		if _tick - _last_tap[key] <= tuning.double_tap_frames:
			intent.press_dash(-1 if key == KEY_A else 1, tuning.buffer_frames)
			_last_tap[key] = -1000
		else:
			_last_tap[key] = _tick
