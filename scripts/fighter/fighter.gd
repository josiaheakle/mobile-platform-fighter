class_name Fighter
extends CharacterBody2D
## A fighter moved only by its own velocity math. Match calls tick() then pose() once per frame.
## States (scripts/fighter/states/) own the behaviour and the transitions.

const TICK := 1.0 / 60.0
const WORLD_LAYER := 1
const PLATFORM_LAYER := 2

const STATES: Dictionary[StringName, GDScript] = {
	&"Idle": preload("res://scripts/fighter/states/idle.gd"),
	&"Walk": preload("res://scripts/fighter/states/walk.gd"),
	&"Run": preload("res://scripts/fighter/states/run.gd"),
	&"JumpSquat": preload("res://scripts/fighter/states/jump_squat.gd"),
	&"Airborne": preload("res://scripts/fighter/states/airborne.gd"),
	&"Land": preload("res://scripts/fighter/states/land.gd"),
	&"Attack": preload("res://scripts/fighter/states/attack.gd"),
}

@export var data: FighterData
@export var player_color := Color(1.0, 0.2, 0.8)
## Facing when placed at a spawn point. 1 = right, -1 = left.
@export var start_facing := 1
## Environment collision box (stage only, never hits). Origin is at the feet.
@export var body_size := Vector2(48, 96)

var intent: FighterIntent
## 1 = facing right, -1 = facing left.
var facing := 1
var state: FighterState
var state_name: StringName
## Frames spent in the current state, counting from 1 on its first tick.
var state_frame := 0
var air_jumps_left := 0
var fast_falling := false
var on_platform := false
var move_runner := MoveRunner.new()
## Hits taken since spawning. Damage percent arrives in milestone 3.
var hits_taken := 0

var _states: Dictionary[StringName, FighterState] = {}
var _drop_frames := 0

@onready var rig: Rig = $Rig


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(WORLD_LAYER, true)
	set_collision_mask_value(PLATFORM_LAYER, true)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = body_size
	shape.shape = rect
	shape.position = Vector2(0, -body_size.y * 0.5)
	add_child(shape)
	rig.set_player_color(player_color)
	for state_id in STATES:
		var s: FighterState = STATES[state_id].new()
		s.fighter = self
		_states[state_id] = s
	change_state(&"Airborne")


func tick() -> void:
	state_frame += 1
	state.tick()
	_tick_drop()
	move_and_slide()
	_update_contact()
	state.after_move()


## Sets the rig to this frame's pose and tint. Runs after every fighter has moved, before hit detection.
func pose() -> void:
	if rig.scale.x != facing:
		rig.scale.x = facing
		rig.reset_physics_interpolation()
	rig.clear_tint()
	if move_runner.finished():
		rig.show_pose(&"idle", 0.0)
		return
	var move := move_runner.move
	rig.show_pose(move.animation, move_runner.frame * TICK)
	match move_runner.phase():
		MoveRunner.Phase.STARTUP:
			rig.tint_limbs(move.hit_limbs, Rig.WINDUP_COLOR, float(move_runner.frame) / move.startup * 0.8)
		MoveRunner.Phase.ACTIVE:
			rig.tint_limbs(move.hit_limbs, Rig.ACTIVE_COLOR, 0.9)
		MoveRunner.Phase.RECOVERY:
			rig.tint_limbs(move.hit_limbs, Rig.RECOVERY_COLOR, 0.5)


func change_state(state_id: StringName) -> void:
	if state:
		state.exit()
	state = _states[state_id]
	state_name = state_id
	state_frame = 0
	state.enter()


func start_attack(move: MoveData) -> void:
	change_state(&"Attack")
	move_runner.start(move)


## Called by Match when one of another fighter's moves hits this one.
func take_hit(_move: MoveData) -> void:
	hits_taken += 1
	rig.tint_all(Rig.HURT_COLOR, 0.7)


## Puts the fighter at a point, standing still, and skips interpolation for the jump.
func place_at(point: Vector2) -> void:
	position = point
	velocity = Vector2.ZERO
	fast_falling = false
	facing = start_facing
	change_state(&"Airborne")
	reset_physics_interpolation()


func apply_gravity() -> void:
	if fast_falling:
		velocity.y = data.fast_fall_speed
	else:
		velocity.y = minf(velocity.y + data.gravity * TICK, data.max_fall_speed)


func ground_move(target_speed: float) -> void:
	velocity.x = move_toward(velocity.x, target_speed, data.traction * TICK)


## With the stick held, horizontal speed is stick × air speed. Without it, momentum carries, capped at air speed.
func air_drift() -> void:
	if intent.move.x != 0.0:
		velocity.x = intent.move.x * data.air_speed
	else:
		velocity.x = clampf(velocity.x, -data.air_speed, data.air_speed)


## Upward speed that reaches the given height under this fighter's gravity.
func jump_velocity(height: float) -> float:
	return -sqrt(2.0 * data.gravity * height)


func drop_through() -> void:
	set_collision_mask_value(PLATFORM_LAYER, false)
	_drop_frames = data.platform_drop_frames


func _tick_drop() -> void:
	if _drop_frames > 0:
		_drop_frames -= 1
		if _drop_frames == 0:
			set_collision_mask_value(PLATFORM_LAYER, true)


func _update_contact() -> void:
	on_platform = false
	if not is_on_floor():
		return
	air_jumps_left = data.air_jumps
	fast_falling = false
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var body := collision.get_collider() as CollisionObject2D
		if collision.get_normal().y < -0.7 and body and body.get_collision_layer_value(PLATFORM_LAYER):
			on_platform = true
