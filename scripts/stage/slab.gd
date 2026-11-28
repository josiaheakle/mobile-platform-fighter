@tool
class_name Slab
extends StaticBody2D
## A rectangular piece of stage. The one size feeds both the collision shape and the drawing.
## Origin is at the top centre, which is where fighters stand.

const WORLD_LAYER := 1
const PLATFORM_LAYER := 2

@export var size := Vector2(400, 40):
	set(value):
		size = value
		queue_redraw()
## One-way platforms can be jumped through from below and dropped through.
@export var one_way := false:
	set(value):
		one_way = value
		queue_redraw()
@export var color := Color(0.2, 0.9, 1.0)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(PLATFORM_LAYER if one_way else WORLD_LAYER, true)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, size.y * 0.5)
	shape.one_way_collision = one_way
	add_child(shape)


func _draw() -> void:
	var rect := Rect2(Vector2(-size.x * 0.5, 0), size)
	draw_rect(rect, Color(color, 0.15))
	draw_rect(rect, color, false, 3.0)
