class_name HurtBlink
extends RefCounted
## The hurt blink of one body (survival-meters "Hurt cue on the body"; damage-feedback design D4):
## white for WHITE_S from the hit, whole until SHOWN_S so the blow's squash and its shut eyes are seen
## (las-manos-en-la-obra D12), then hidden and shown at `hz` until `duration_s`, or a steady tint for that
## time with "Reducir destellos". A pure state stepped by the look that draws it:
## time comes only from the frames it is given.

## Slack for the frame times added up in floats.
const EPSILON_S: float = 0.000001
## How long the white of the hit lasts: the same at any frame rate.
const WHITE_S: float = 0.05
## Nothing hides the body before this.
const SHOWN_S: float = 0.2

var duration_s: float = 0.6
var hz: float = 10.0

## How many blinks have started on this body (tests read it).
var starts: int = 0
var _active: bool = false
var _elapsed_s: float = 0.0


func _init(blink_s: float = 0.6, blink_hz: float = 10.0) -> void:
	duration_s = blink_s
	hz = blink_hz


## A hit: the blink starts again from its white frame.
func start() -> void:
	starts += 1
	_active = true
	_elapsed_s = 0.0


## After a drawn frame of `delta` seconds.
func advance(delta: float) -> void:
	if not _active:
		return
	_elapsed_s += maxf(delta, 0.0)
	if _elapsed_s >= duration_s - EPSILON_S:
		_active = false


func active() -> bool:
	return _active


## Whether this frame draws the body white: for WHITE_S from the hit, never with reduce flashes.
func white(reduce_flashes: bool) -> bool:
	return _active and not reduce_flashes and _elapsed_s < WHITE_S - EPSILON_S


## Whether this frame hides the body: half of each blink once SHOWN_S has passed.
func hidden(reduce_flashes: bool) -> bool:
	if not _active or reduce_flashes or _elapsed_s < SHOWN_S - EPSILON_S:
		return false
	return int(floor((_elapsed_s - SHOWN_S) * hz * 2.0 + EPSILON_S)) % 2 == 0


## Whether this frame tints the body: the whole blink, only with reduce flashes.
func tinted(reduce_flashes: bool) -> bool:
	return _active and reduce_flashes
