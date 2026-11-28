extends Node2D
## Owns the tick order. Milestone 1: one fighter, its intent sources, and a reset when it falls off.

## Temporary until blast zones (milestone 3): past these, the fighter goes back to the spawn point.
const RESET_BOUNDS := Rect2(-400, -600, 2080, 1600)

@onready var _fighter: Fighter = $Fighter
@onready var _spawn: Marker2D = $Stage/Spawn
@onready var _debug: DebugLabel = $UI/Debug

var _intent := FighterIntent.new()
var _sources: Array[IntentSource] = []


func _ready() -> void:
	for child in $Input.get_children():
		_sources.append(child as IntentSource)
	_fighter.intent = _intent
	_fighter.place_at(_spawn.position)
	_debug.fighter = _fighter


func _physics_process(_delta: float) -> void:
	# 1. Read intents.
	_intent.begin_tick()
	for source in _sources:
		source.write(_intent, _fighter.facing)
	# 2. Fighters update state and move.
	_fighter.tick()
	# 3. Out of bounds.
	if not RESET_BOUNDS.has_point(_fighter.position):
		_fighter.place_at(_spawn.position)
