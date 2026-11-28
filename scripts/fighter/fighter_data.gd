class_name FighterData
extends Resource
## One fighter's numbers. Distances in px, speeds in px/s, durations in frames (60 per second).

@export var display_name := "Fighter"

@export_group("Ground")
@export var walk_speed := 300.0
@export var run_speed := 560.0
## How fast ground speed changes toward its target (px/s per second). Also the stopping friction.
@export var traction := 3000.0

@export_group("Air")
## Top horizontal speed in the air. With the stick held, air speed is stick × this.
@export var air_speed := 360.0
@export var gravity := 3000.0
@export var max_fall_speed := 900.0
@export var fast_fall_speed := 1400.0

@export_group("Jumps")
@export var jump_squat_frames := 4
@export var full_hop_height := 220.0
@export var short_hop_height := 100.0
@export var double_jump_height := 200.0
@export var air_jumps := 1
@export var landing_frames := 4
## Frames the fighter ignores platforms after dropping through one.
@export var platform_drop_frames := 10

@export_group("Moves")
## Move name -> MoveData. Names: jab (more arrive in milestone 5).
@export var moves: Dictionary[StringName, MoveData] = {}
