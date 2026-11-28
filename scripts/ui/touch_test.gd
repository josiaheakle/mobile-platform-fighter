extends Node2D
## Milestone 0 hello world: draws a circle under every touch point and shows FPS.
## Proves the web export receives multi-touch on the phone.

const TOUCH_RADIUS := 60.0
const COLORS: Array[Color] = [
	Color(1.0, 0.2, 0.8), # pink
	Color(0.2, 1.0, 0.4), # green
	Color(0.6, 0.3, 1.0), # purple
	Color(1.0, 0.9, 0.2), # yellow
]

## Touch index -> current position.
var _touches: Dictionary[int, Vector2] = {}

@onready var _info: Label = $Info


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = event.position
		else:
			_touches.erase(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		_touches[event.index] = event.position
		queue_redraw()


func _process(_delta: float) -> void:
	_info.text = "FPS %d   touches %d   view %s" % [
		Engine.get_frames_per_second(),
		_touches.size(),
		get_viewport_rect().size,
	]


func _draw() -> void:
	for index in _touches:
		var color := COLORS[index % COLORS.size()]
		var pos := _touches[index]
		draw_circle(pos, TOUCH_RADIUS, Color(color, 0.35))
		draw_arc(pos, TOUCH_RADIUS, 0.0, TAU, 48, color, 4.0)
		draw_string(ThemeDB.fallback_font, pos + Vector2(-8, -TOUCH_RADIUS - 12), str(index), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, color)
