class_name PressLatch
extends RefCounted
## sin-apretar: a button that one press holds down. The press turns it on, and it stays on after the
## button comes up for as long as there is something to go on with; the next press turns it off, and
## that press does nothing else. A button kept down reads down as always, so holding still works.
## It only counts presses: whoever owns the button says each frame whether there is something to go
## on with.

## Turned on by a press and not yet off.
var on: bool = false
var _was_down: bool = false
# The press that turned it off, or one that came in a rest: nothing until the button comes up.
var _spent: bool = false
# suelta-al-caer: frames left in which a press begins nothing.
var _rest: int = 0


## One frame: `down` is the button itself, `goes_on` whether what the press began still goes on. True
## while the button counts as held.
func update(down: bool, goes_on: bool) -> bool:
	if down and not _was_down:
		_spent = on or _rest > 0
		on = not _spent
	elif not down:
		_spent = false
		on = on and goes_on
	_was_down = down
	_rest = maxi(_rest - 1, 0)
	return on or (down and not _spent)


## One frame, whichever way the player plays: with the option on as `update`, else as `follow`.
func read(one_press: bool, down: bool, goes_on: bool) -> bool:
	return update(down, goes_on) if one_press else follow(down)


## One frame with the option off: the button is what it is.
func follow(down: bool) -> bool:
	on = false
	_spent = false
	_rest = 0
	_was_down = down
	return down


## What the press began is over: off, without a press.
func let_go() -> void:
	on = false


## suelta-al-caer: the next `frames` frames a press begins nothing: it was on its way to let go of what
## has just ended by itself.
func rest(frames: int) -> void:
	_rest = frames


## Held for the player: on, with the button up.
func holds() -> bool:
	return on and not _was_down
