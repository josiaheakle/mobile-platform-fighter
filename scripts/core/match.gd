extends Node2D
## Owns the tick order, hit detection and hitstop.
## Fighters are the children of Fighters. Each one's intent sources are the children of
## the node with the same name under Input (none = it stands still, like the training dummy).

## Temporary until blast zones (milestone 3): past these, a fighter goes back to its spawn point.
const RESET_BOUNDS := Rect2(-400, -600, 2080, 1600)

@export var combat: CombatTuning

## Frames left in the current hitstop. While above 0, fighters and their poses are frozen.
var hitstop := 0

var _fighters: Array[Fighter] = []
var _sources: Dictionary[Fighter, Array] = {}
var _spawns: Dictionary[Fighter, Vector2] = {}


func _ready() -> void:
	var index := 0
	for fighter: Fighter in $Fighters.get_children():
		index += 1
		_fighters.append(fighter)
		fighter.intent = FighterIntent.new()
		var input := get_node_or_null("Input/" + fighter.name)
		_sources[fighter] = input.get_children() if input else []
		_spawns[fighter] = get_node("Stage/Spawn%d" % index).position
		fighter.place_at(_spawns[fighter])
	$UI/Debug.match_node = self


func fighters() -> Array[Fighter]:
	return _fighters


func _physics_process(_delta: float) -> void:
	var frozen := hitstop > 0
	# 1. Read intents.
	for fighter in _fighters:
		fighter.intent.begin_tick(not frozen)
		for source: IntentSource in _sources[fighter]:
			source.write(fighter.intent, fighter.facing)
	if frozen:
		hitstop -= 1
		return
	# 2. Fighters update state and move.
	for fighter in _fighters:
		fighter.tick()
	# 3. Pose the rigs.
	for fighter in _fighters:
		fighter.pose()
	# 4. Detect and apply hits.
	_detect_hits()
	# 5. Out of bounds.
	for fighter in _fighters:
		if not RESET_BOUNDS.has_point(fighter.position):
			fighter.place_at(_spawns[fighter])


## Every active hit limb against every limb of every other fighter, in fighter order,
## so the result is the same every time.
func _detect_hits() -> void:
	for attacker in _fighters:
		var runner := attacker.move_runner
		if not runner.is_active():
			continue
		for target in _fighters:
			if target == attacker or runner.hit_targets.has(target):
				continue
			if _overlaps(attacker, runner.move, target):
				runner.hit_targets.append(target)
				target.take_hit(runner.move)
				hitstop = maxi(hitstop, combat.hitstop_frames(runner.move.damage))


func _overlaps(attacker: Fighter, move: MoveData, target: Fighter) -> bool:
	for limb_name in move.hit_limbs:
		var hit := attacker.rig.limbs[limb_name].global_polygon(move.hitbox_scale)
		for hurt: Limb in target.rig.limbs.values():
			if not Geometry2D.intersect_polygons(hit, hurt.global_polygon()).is_empty():
				return true
	return false
