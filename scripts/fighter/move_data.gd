class_name MoveData
extends Resource
## One attack. Frames count from 1 on the tick the move starts.

@export var startup := 3
@export var active := 2
@export var recovery := 12
## Limbs (by node name in the rig) that hit during active frames.
@export var hit_limbs: Array[StringName] = []
## Hit limbs are scaled about their centre by this much while active.
@export var hitbox_scale := 1.0
@export var damage := 3.0
## From this frame on, pressing attack again restarts the move (jab into jab). 0 = never.
@export var cancel_from := 0
## Animation in the rig's AnimationPlayer. Its frame n is at time n / 60.
@export var animation: StringName


func total_frames() -> int:
	return startup + active + recovery
