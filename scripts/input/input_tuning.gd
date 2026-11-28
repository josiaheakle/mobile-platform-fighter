class_name InputTuning
extends Resource
## Every input threshold in one place. Edit data/tuning/input_tuning.tres to tune.

@export_group("Buffer")
## Ticks a press stays available before it expires.
@export var buffer_frames := 5

@export_group("Joystick")
## Finger distance (px) for a full stick.
@export var joystick_radius := 90.0
## Stick values below this read as zero.
@export var stick_deadzone := 0.2
## A flick is the stick going from the deadzone past this value...
@export var flick_threshold := 0.75
## ...within this many ticks.
@export var flick_frames := 4
## Stick up past this keeps a jump held (full hop instead of short hop).
@export var jump_hold_threshold := 0.5
## Stick down past this counts as holding down (drop through platforms).
@export var down_hold_threshold := 0.6

@export_group("Attack button")
## Radius (px) of the temporary attack button. Touches a little outside it still count.
@export var attack_button_radius := 70.0

@export_group("Keyboard")
## Two taps of A or D within this many ticks dash.
@export var double_tap_frames := 12
