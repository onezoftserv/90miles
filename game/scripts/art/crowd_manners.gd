class_name CrowdManners
extends RefCounted
## la-gente-tambien (art-pass "The people of a set piece"): what a crowd does while its scene stands, worked
## out from the scene's own clock and each figure's place in it, so nobody is told anything: a couple dances,
## guests clap in turn, a queue moves up, looks who is ahead and settles again. Static and pure; whole pixels.

## A beat of the music, and what the couple does in each eight of them: they go round each other and change
## sides in the first three, then step to either side.
const BEAT_S: float = 0.6
const BAR_BEATS: int = 8
const TURN_BEATS: float = 3.0
## How far from each other's middle they dance, across and in depth.
const DANCE_PX: Vector2 = Vector2(8.0, 6.0)
## A guest claps this many beats of every `CLAP_EVERY`, each a part of a beat after the one before.
const CLAP_BEATS: int = 4
const CLAP_EVERY: int = 12
const GUEST_LATE_BEATS: float = 0.2
const CLAP_FPS: float = 6.0
## The queue: one of them at a time leaves its place for a moment, so far ahead and so long.
const SHUFFLE_EVERY_S: float = 7.0
const SHUFFLE_PX: float = 3.0
const SHUFFLE_STEP_S: float = 0.3
const SHUFFLE_LOOK_S: float = 1.4
## Then the look goes down the line, one after the other.
const GLANCE_AT_S: float = 3.6
const GLANCE_LATE_S: float = 0.18
const GLANCE_S: float = 0.9

## Which half of the couple a figure is.
const LEADS: int = 0
const FOLLOWS: int = 1


## Where the dancer `half` of the couple is from their middle at `clock_s`, and the way to the other one.
static func dance(half: int, clock_s: float) -> Vector2:
	var beats: float = clock_s / BEAT_S
	var bar: int = floori(beats / BAR_BEATS)
	var into: float = beats - bar * BAR_BEATS
	var turns: float = bar + clampf(into / TURN_BEATS, 0.0, 1.0)
	var angle: float = turns * PI + (PI if half == LEADS else 0.0)
	var at := Vector2(cos(angle) * DANCE_PX.x, sin(angle) * DANCE_PX.y)
	if into >= TURN_BEATS:
		at.x += sway(clock_s)
	return at.round()


## The step to one side and the other on the beat: -1, 0, 1, 0.
static func sway(clock_s: float) -> float:
	return [-1.0, 0.0, 1.0, 0.0][posmod(floori(clock_s / BEAT_S), 4)]


## Whether they are going round each other now (their legs walk).
static func turning(clock_s: float) -> bool:
	return fposmod(clock_s / BEAT_S, BAR_BEATS) < TURN_BEATS


## Whether guest `index` claps now, and whether its hands are together.
static func claps(index: int, clock_s: float) -> bool:
	return fposmod(clock_s / BEAT_S - index * GUEST_LATE_BEATS, CLAP_EVERY) < CLAP_BEATS


static func clapped(index: int, clock_s: float) -> bool:
	return posmod(floori((clock_s - index * GUEST_LATE_BEATS * BEAT_S) * CLAP_FPS), 2) == 0


## A guest's nod on the beat, down a pixel, each a little after the one before.
static func nod(index: int, clock_s: float) -> float:
	return 1.0 if fposmod(clock_s / BEAT_S - index * GUEST_LATE_BEATS, 2.0) < 1.0 else 0.0


## How far ahead of its place the queuer `index` of `count` stands at `clock_s`, in whole pixels: one at a
## time, never two.
static func ahead(index: int, count: int, clock_s: float) -> float:
	var into: float = _shuffle_into(index, count, clock_s)
	if into < 0.0 or into > SHUFFLE_STEP_S * 2.0 + SHUFFLE_LOOK_S:
		return 0.0
	if into < SHUFFLE_STEP_S:
		return roundf(SHUFFLE_PX * into / SHUFFLE_STEP_S)
	if into < SHUFFLE_STEP_S + SHUFFLE_LOOK_S:
		return SHUFFLE_PX
	return roundf(SHUFFLE_PX * (1.0 - (into - SHUFFLE_STEP_S - SHUFFLE_LOOK_S) / SHUFFLE_STEP_S))


## Whether queuer `index` looks aside now: at how long it takes from its step out, or when the look goes down
## the line.
static func looks_aside(index: int, count: int, clock_s: float) -> bool:
	var into: float = _shuffle_into(index, count, clock_s)
	if into >= SHUFFLE_STEP_S and into < SHUFFLE_STEP_S + SHUFFLE_LOOK_S:
		return true
	var late: float = fposmod(clock_s, SHUFFLE_EVERY_S) - GLANCE_AT_S - index * GLANCE_LATE_S
	return late >= 0.0 and late < GLANCE_S


# The seconds since queuer `index` began its step out, or -1 when it is not its turn.
static func _shuffle_into(index: int, count: int, clock_s: float) -> float:
	var turn: int = floori(clock_s / SHUFFLE_EVERY_S)
	# Not in order: the last, the first, the one in the middle.
	if posmod(turn * 2 + count - 1, maxi(count, 1)) != index:
		return -1.0
	return clock_s - turn * SHUFFLE_EVERY_S
