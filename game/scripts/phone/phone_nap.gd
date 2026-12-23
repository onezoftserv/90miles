class_name PhoneNap
extends RefCounted
## que-duerma-la-pantalla: the game keeps the phone's screen lit, because a thumb that rests is still playing.
## A menu left open on a table is not: after a while with no touch the phone may put its screen out in its own
## time, as with any program. Never in play, nor with friends in the run or awaited, whom it would leave.

## With no finger, key or gamepad. Longer than any page of the game takes to read.
const LEFT_ALONE_S: float = 180.0

## Tells the phone whether to keep its screen lit. Tests answer it.
var keep_lit: Callable = DisplayServer.screen_set_keep_on
var _lit: bool = true
var _still_s: float = 0.0


## Somebody is there.
func touched() -> void:
	_still_s = 0.0
	_light(true)


## `delta` more; `in_use` while the game is played or others count on this phone.
func pass_time(delta: float, in_use: bool) -> void:
	if in_use:
		touched()
		return
	_still_s += delta
	if _still_s >= LEFT_ALONE_S:
		_light(false)


func _light(on: bool) -> void:
	if on != _lit:
		_lit = on
		keep_lit.call(on)
