class_name FighterState
extends RefCounted
## One fighter state. tick() runs before the fighter moves, after_move() right after.
## exit() runs when the fighter leaves the state.
## A state changes state by calling fighter.change_state().

var fighter: Fighter


func enter() -> void:
	pass


func tick() -> void:
	pass


func exit() -> void:
	pass


func after_move() -> void:
	pass
