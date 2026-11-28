@tool
class_name Limb
extends Node2D
## One rig part. Its polygon is both what you see and what hits and gets hit:
## _draw() fills it, and hit detection intersects global_polygon() with other limbs.
## Keep polygons convex.

@export var polygon := PackedVector2Array():
	set(value):
		polygon = value
		queue_redraw()
## Multiplies the player color. Limbs on the far side of the body are darker.
@export_range(0.0, 1.0) var shade := 1.0:
	set(value):
		shade = value
		queue_redraw()

var base_color := Color(1.0, 0.2, 0.8):
	set(value):
		base_color = value
		queue_redraw()
## Blended over the base color by tint.a. Alpha 0 = no tint.
var tint := Color(0, 0, 0, 0):
	set(value):
		tint = value
		queue_redraw()


func _draw() -> void:
	var color := Color(base_color.r * shade, base_color.g * shade, base_color.b * shade)
	draw_colored_polygon(polygon, color.lerp(Color(tint, 1.0), tint.a))


## The polygon in world space, optionally scaled about its centre (for move hitbox scaling).
func global_polygon(scale_factor := 1.0) -> PackedVector2Array:
	var points := polygon
	if scale_factor != 1.0:
		var center := Vector2.ZERO
		for p in points:
			center += p
		center /= points.size()
		points = PackedVector2Array()
		for p in polygon:
			points.append(center + (p - center) * scale_factor)
	return global_transform * points
