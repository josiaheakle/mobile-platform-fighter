class_name TouchIntentSource
extends IntentSource
## Reads the on-screen joystick. A gentle push walks, a quick flick sideways dashes,
## a flick up jumps (keep it up for a full hop), a flick down fast-falls, holding down drops.
## A tap on the temporary attack button is a neutral attack.
## Milestone 4 replaces it with the drag-direction attack button and the swipe area.

@export var joystick: VirtualJoystick
@export var attack_button: AttackButton

var _prev := Vector2.ZERO
## Ticks since each axis was last inside the deadzone.
var _rest_age := Vector2i.ZERO


func write(intent: FighterIntent, _facing: int) -> void:
	var stick := _apply_deadzone(joystick.value)
	intent.add_move(stick)

	var t := tuning.flick_threshold
	if _flicked(stick.x, _prev.x, _rest_age.x, t):
		intent.press_dash(1, tuning.buffer_frames)
	elif _flicked(stick.x, _prev.x, _rest_age.x, -t):
		intent.press_dash(-1, tuning.buffer_frames)
	if _flicked(stick.y, _prev.y, _rest_age.y, -t):
		intent.press_jump(tuning.buffer_frames)
	elif _flicked(stick.y, _prev.y, _rest_age.y, t):
		intent.press_fast_fall(tuning.buffer_frames)

	if attack_button.take_press():
		intent.press_attack(FighterIntent.Dir.NEUTRAL, tuning.buffer_frames)

	if stick.y <= -tuning.jump_hold_threshold:
		intent.jump_held = true
	if stick.y >= tuning.down_hold_threshold:
		intent.down_held = true

	_rest_age.x = 0 if stick.x == 0.0 else _rest_age.x + 1
	_rest_age.y = 0 if stick.y == 0.0 else _rest_age.y + 1
	_prev = stick


## True when the axis crosses the threshold this tick, soon enough after leaving rest.
## A negative threshold means the negative direction.
func _flicked(now: float, before: float, rest_age: int, threshold: float) -> bool:
	if rest_age > tuning.flick_frames:
		return false
	if threshold > 0.0:
		return now >= threshold and before < threshold
	return now <= threshold and before > threshold


## Zero inside the deadzone, then rescaled so the stick still reaches 1.
func _apply_deadzone(raw: Vector2) -> Vector2:
	var out := Vector2.ZERO
	for axis in 2:
		var v := raw[axis]
		if absf(v) > tuning.stick_deadzone:
			out[axis] = signf(v) * (absf(v) - tuning.stick_deadzone) / (1.0 - tuning.stick_deadzone)
	return out
