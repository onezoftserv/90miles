class_name PendingIntent
extends RefCounted
## One intent a client has sent and predicted but the host has not acknowledged yet.

## The press count goes round after this many (it travels in 5 bits of the intent's flags).
const PRESS_CYCLE: int = 32

var seq: int = 0
var intent: MoveIntent = MoveIntent.new()
## The client's physics step for this intent; the host steps the body by the same amount.
var delta: float = 0.0
## la-tecla-que-no-se-pierde: how many times the interact button had gone down by this intent, counted
## round from PRESS_CYCLE - 1 to 0.
var presses: int = 0


static func create(number: int, move_intent: MoveIntent, step_s: float, press_count: int = 0) -> PendingIntent:
	var pending := PendingIntent.new()
	pending.seq = number
	pending.intent = move_intent
	pending.delta = step_s
	pending.presses = press_count
	return pending
