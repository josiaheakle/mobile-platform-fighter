class_name DebugOverlay
extends Control
## Per-fighter readout plus hurtboxes (every limb), active hitboxes and the environment box.
## Toggle with F3 or the DEBUG button at the top right. Draws the game's tick positions,
## so it can sit a fraction of a frame off the smoothed visuals.

const HURT_COLOR := Color(1.0, 0.9, 0.2, 0.9)
const HIT_COLOR := Color(1.0, 0.1, 0.1)
const BODY_COLOR := Color(0.3, 0.6, 1.0, 0.7)

## Set by Match.
var match_node: Node

var _label: Label
var _button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.position = Vector2(16, 12)
	_label.add_theme_font_size_override(&"font_size", 15)
	_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_label.add_theme_constant_override(&"outline_size", 4)
	add_child(_label)
	_button = Button.new()
	_button.text = "DEBUG"
	_button.toggle_mode = true
	_button.button_pressed = true
	_button.focus_mode = Control.FOCUS_NONE
	_button.add_theme_font_size_override(&"font_size", 20)
	_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_button.position += Vector2(-16, 12)
	_button.toggled.connect(func(_on: bool) -> void: queue_redraw())
	add_child(_button)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F3:
		_button.button_pressed = not _button.button_pressed


func _process(_delta: float) -> void:
	_label.visible = _button.button_pressed
	if _label.visible:
		_label.text = _describe()
	queue_redraw()


func _describe() -> String:
	var lines := PackedStringArray()
	lines.append("FPS %d   hitstop %d" % [Engine.get_frames_per_second(), match_node.hitstop])
	for f: Fighter in match_node.fighters():
		lines.append("")
		lines.append("%s  %s frame %d   %s" % [f.name, f.state_name, f.state_frame, f.move_runner.describe()])
		lines.append("vel (%.0f, %.0f)  floor %s  platform %s  air jumps %d  fast-fall %s  hits taken %d" % [
			f.velocity.x, f.velocity.y, _yes(f.is_on_floor()), _yes(f.on_platform),
			f.air_jumps_left, _yes(f.fast_falling), f.hits_taken,
		])
		lines.append(f.intent.describe())
	return "\n".join(lines)


func _draw() -> void:
	if not _button.button_pressed:
		return
	var to_screen := get_viewport().get_canvas_transform()
	for f: Fighter in match_node.fighters():
		var box := Rect2(f.position - Vector2(f.body_size.x * 0.5, f.body_size.y), f.body_size)
		draw_rect(Rect2(to_screen * box.position, box.size * to_screen.get_scale()), BODY_COLOR, false, 1.0)
		for limb: Limb in f.rig.limbs.values():
			_outline(to_screen * limb.global_polygon(), HURT_COLOR, 1.0)
		if f.move_runner.is_active():
			var move := f.move_runner.move
			for limb_name in move.hit_limbs:
				var poly := to_screen * f.rig.limbs[limb_name].global_polygon(move.hitbox_scale)
				draw_colored_polygon(poly, Color(HIT_COLOR, 0.45))
				_outline(poly, HIT_COLOR, 2.0)


func _outline(poly: PackedVector2Array, color: Color, width: float) -> void:
	var closed := poly.duplicate()
	closed.append(poly[0])
	draw_polyline(closed, color, width)


func _yes(value: bool) -> String:
	return "yes" if value else "no"
