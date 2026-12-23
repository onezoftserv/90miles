class_name TouchButton
extends RefCounted
## con-los-dedos: one button drawn on the glass. It stands for one input of a gamepad, so the game hears
## the same thing as from a gamepad's button, and it goes by its picture wherever a key is named.

var id: StringName
## The gamepad's button, or JOY_BUTTON_INVALID for one of its triggers (`axis`).
var button: JoyButton = JOY_BUTTON_INVALID
var axis: JoyAxis = JOY_AXIS_INVALID
## In units (PhoneFit).
var center: Vector2 = Vector2.ZERO
var radius: float = 20.0
var shown: bool = true
## It would do something now; drawn dim otherwise, and it can be pressed all the same.
var useful: bool = true
var down: bool = false
## What it began goes on with no finger on it (a crouch): drawn as if it were down.
var lit: bool = false
## The frame it went down in, and whether it only waits to have been down long enough (TouchControls).
var since: int = 0
var leaving: bool = false
## The frame it last came up in, and whether a new press waits for the game to have seen that.
var up_since: int = -100
var waiting: bool = false
## The finger on it, or -1.
var finger: int = -1


static func of_button(called: StringName, joy: JoyButton) -> TouchButton:
	var made := TouchButton.new()
	made.id = called
	made.button = joy
	return made


static func of_trigger(called: StringName, joy: JoyAxis) -> TouchButton:
	var made := TouchButton.new()
	made.id = called
	made.axis = joy
	return made


## How far outside its edge `at` is: a finger is wider than what it aims at.
func distance(at: Vector2) -> float:
	return at.distance_to(center) - radius


func event(pressed: bool) -> InputEvent:
	if button != JOY_BUTTON_INVALID:
		var press := InputEventJoypadButton.new()
		press.device = TouchNames.DEVICE
		press.button_index = button
		press.pressed = pressed
		press.pressure = 1.0 if pressed else 0.0
		return press
	var pull := InputEventJoypadMotion.new()
	pull.device = TouchNames.DEVICE
	pull.axis = axis
	pull.axis_value = 1.0 if pressed else 0.0
	return pull
