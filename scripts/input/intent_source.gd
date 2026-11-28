class_name IntentSource
extends Node
## Base for anything that writes a FighterIntent: keyboard, touch, gamepad, dummy.
## Match calls write() once per tick. A fighter can have several sources writing the same intent.

@export var tuning: InputTuning


func write(_intent: FighterIntent, _facing: int) -> void:
	pass
