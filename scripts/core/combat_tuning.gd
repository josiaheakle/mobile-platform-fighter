class_name CombatTuning
extends Resource
## Global combat constants. Edit data/tuning/combat_tuning.tres to tune.

@export_group("Hitstop")
## On hit, both fighters freeze for base + damage × per_damage frames (rounded down).
@export var hitstop_base := 3
@export var hitstop_per_damage := 1.0 / 3.0


func hitstop_frames(damage: float) -> int:
	return hitstop_base + floori(damage * hitstop_per_damage)
