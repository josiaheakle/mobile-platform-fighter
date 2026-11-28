class_name AttackButton
extends Control
## Temporary attack button at the bottom right: a touch on it is one neutral attack.
## It fires on touch down. Milestone 4 replaces it with the drag-direction button.

const COLOR := Color(0.2, 0.9, 1.0)

@export var tuning: InputTuning

var _presses := 0
var _touch := -1


## True once per press since the last call.
func take_press() -> bool:
	var pressed := _presses > 0
	_presses = 0
	return pressed


func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch:
		return
	if event.pressed and _touch == -1 and event.position.distance_to(_center()) <= tuning.attack_button_radius * 1.3:
		_touch = event.index
		_presses += 1
		queue_redraw()
	elif not event.pressed and event.index == _touch:
		_touch = -1
		queue_redraw()


func _center() -> Vector2:
	var view := get_viewport_rect().size
	var r := tuning.attack_button_radius
	return Vector2(view.x - r - 70.0, view.y - r - 70.0)


func _draw() -> void:
	var r := tuning.attack_button_radius
	var held := _touch != -1
	draw_circle(_center(), r, Color(COLOR, 0.35 if held else 0.12))
	draw_arc(_center(), r, 0.0, TAU, 48, Color(COLOR, 0.8), 3.0)
	draw_string(ThemeDB.fallback_font, _center() + Vector2(-22, 9), "ATK", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, COLOR)
