class_name Rig
extends Node2D
## The fighter's body: pivots, Limb polygons and an AnimationPlayer that the fighter
## seeks to an exact frame each tick (its process callback is Manual).

const WINDUP_COLOR := Color(1.0, 0.55, 0.1)
const ACTIVE_COLOR := Color(1.0, 1.0, 1.0)
const RECOVERY_COLOR := Color(0.1, 0.05, 0.15)
const HURT_COLOR := Color(1.0, 0.15, 0.15)

var limbs: Dictionary[StringName, Limb] = {}

@onready var animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_collect(self)


func set_player_color(color: Color) -> void:
	for limb in limbs.values():
		limb.base_color = color


## Shows the animation at an exact time. Called every tick, so the pose always matches frame data.
func show_pose(anim: StringName, time: float) -> void:
	if animation.assigned_animation != anim:
		animation.play(anim)
	animation.seek(time, true)


func clear_tint() -> void:
	for limb in limbs.values():
		limb.tint = Color(0, 0, 0, 0)


func tint_limbs(names: Array[StringName], color: Color, amount: float) -> void:
	for limb_name in names:
		limbs[limb_name].tint = Color(color, amount)


func tint_all(color: Color, amount: float) -> void:
	for limb in limbs.values():
		limb.tint = Color(color, amount)


func _collect(node: Node) -> void:
	for child in node.get_children():
		if child is Limb:
			limbs[child.name] = child
		_collect(child)
