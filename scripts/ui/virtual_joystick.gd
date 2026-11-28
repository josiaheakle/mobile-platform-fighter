class_name VirtualJoystick
extends Control
## Floating joystick on the left half of the screen: it centres where the finger lands.
## Only records the raw stick value. TouchIntentSource turns it into an intent each tick.

const COLOR := Color(1.0, 0.2, 0.8)

@export var tuning: InputTuning

## Raw stick, -1..1 per axis. +y is down.
var value := Vector2.ZERO

var _touch := -1
var _center := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch == -1 and event.position.x < get_viewport_rect().size.x * 0.5:
			_touch = event.index
			_center = event.position
			value = Vector2.ZERO
		elif not event.pressed and event.index == _touch:
			_touch = -1
			value = Vector2.ZERO
		queue_redraw()
	elif event is InputEventScreenDrag and event.index == _touch:
		value = ((event.position - _center) / tuning.joystick_radius).limit_length(1.0)
		queue_redraw()


func _draw() -> void:
	var radius := tuning.joystick_radius
	if _touch == -1:
		var hint := Vector2(radius + 60.0, get_viewport_rect().size.y - radius - 60.0)
		draw_arc(hint, radius, 0.0, TAU, 48, Color(COLOR, 0.25), 3.0)
		return
	draw_arc(_center, radius, 0.0, TAU, 48, Color(COLOR, 0.6), 3.0)
	draw_circle(_center + value * radius, radius * 0.4, Color(COLOR, 0.5))
