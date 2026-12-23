class_name HostClock
extends RefCounted
## sin-brincos (coop-networking "What the host moves is drawn by the host's clock"): a client's idea of
## what time it is on the host. Every state the host sends carries the physics step it was true at, so a
## client can draw it at the pace it happened, however unevenly the line brings it. The session holds one
## for every body, creature and companion it draws, so all of them are drawn at the same moment.
##
## Two things are measured from the players' states as they come (each comes every 0.05 s, all the time):
## the quickest the line has brought one lately, and how far back the drawing must stay to have the next
## state in hand most of the time, lost ones counted. The drawing stays that far back and no more:
## DELAY_MIN_S on a good line, more on an uneven one. For a state that comes later still it does not wait:
## SnapshotInterpolator carries on along the way for a moment, which costs less than drawing everything
## later all the time (a bite seen late is a bite taken).

## telefono-humilde: every copy tells the time by steps of a sixtieth of a second. A phone whose world takes 30 a
## second, each twice as long, counts two for each.
const STEPS_PER_S: int = 60
## Never less than this behind: a state every 0.05 s, and the frames of both peers it falls between.
const DELAY_MIN_S: float = 0.075
## Never more: past this, a body is better drawn a little wrong than any later.
const DELAY_MAX_S: float = 0.25
## The share of the states that must be in hand in time.
const IN_TIME_SHARE: float = 0.8
## The waits the delay is worked out from (five seconds of two players' states), and how many come
## between two workings-out. Each is kept as it was against the quickest state of its own moment: a host
## or a line that stood still changes what is quickest, and says nothing of how even the line is.
const WAITS_KEPT: int = 200
const WAITS_A_LOOK: int = 10
## The quickest state is looked for in the last two spans of this long, so a line that gets slower, or a
## host whose steps fall behind, is taken as it is now.
const QUICKEST_SPAN_S: float = 2.0
## A state this much later than the quickest is no late state: the host stood still and its steps with
## it, or it is another host. The time starts again from it.
const RESTART_S: float = 0.75
## How much faster or slower than the host's the drawn time runs while the delay changes: nobody sees a
## body walk a tenth faster.
const SLEW: float = 0.1
## camina-parejo: how much slower when it is past the newest state and has to go back: whoever sent them lost
## steps for good, and what is drawn there is a guess that runs ahead.
const SLEW_BACK: float = 0.5
## Farther off than this, the drawn time goes to its place at once.
const JUMP_S: float = 0.5

## Never less than this behind. camina-parejo: a clock that hears a state every frame, not every 0.05 s,
## may stay nearer.
var least_s: float = DELAY_MIN_S
## How long each of the two spans is that the quickest state is looked for in.
var span_s: float = QUICKEST_SPAN_S

# This peer's count: the steps up to the engine's frame `_counted_at`, and how many each has counted since.
static var _counted: int = 0
static var _counted_at: int = 0
static var _each: int = 1

# The quickest state (its arrival minus its own time) of this span and of the last one; INF before one.
var _quickest_s: float = INF
var _quickest_before_s: float = INF
var _span_from_s: float = -INF
# Each source's newest state, in the host's time, and the newest of all.
var _newest_s: Dictionary[int, float] = {}
var _heard_s: float = -INF
var _waits: PackedFloat64Array = PackedFloat64Array()
var _next_wait: int = 0
var _delay_s: float = DELAY_MIN_S
var _drawn_s: float = NAN
var _drawn_at_s: float = 0.0


## The step the host is on now, sent with each of its states: on a computer, the engine's own count.
static func step_now() -> int:
	var frames: int = Engine.get_physics_frames()
	if in_one() != _each:
		_counted += (frames - _counted_at) * _each
		_counted_at = frames
		_each = in_one()
	return _counted + (frames - _counted_at) * _each


## The host's time of a step, in seconds.
static func seconds(step: int) -> float:
	return float(step) / float(Engine.physics_ticks_per_second * in_one())


## How many steps this peer counts, and its own player walks, in one of the world's.
static func in_one() -> int:
	return maxi(STEPS_PER_S / Engine.physics_ticks_per_second, 1)


## `source`'s state of `sent_s` (the host's time) came at `now_s` (this peer's time). One no newer than
## the source's last is not counted.
func hear(source: int, sent_s: float, now_s: float) -> void:
	if not is_finite(sent_s) or not is_finite(now_s):
		return
	var took_s: float = now_s - sent_s
	if known() and absf(took_s - quickest_s()) > RESTART_S:
		start_again()
	var before_s: float = _newest_s.get(source, NAN)
	if sent_s <= before_s:
		return
	_newest_s[source] = sent_s
	_heard_s = maxf(_heard_s, sent_s)
	if now_s - _span_from_s >= span_s:
		_quickest_before_s = _quickest_s if now_s - _span_from_s < 2.0 * span_s else INF
		_quickest_s = INF
		_span_from_s = now_s
	_quickest_s = minf(_quickest_s, took_s)
	if is_finite(before_s):
		_count_wait(now_s - before_s - quickest_s())


## Whether a state has been heard.
func known() -> bool:
	return is_finite(quickest_s())


## The host's time to draw at `now_s`, NAN before the first state. It runs at the host's pace, or a
## tenth off it while the delay changes (half, going back from where nothing is known), and jumps only when it is JUMP_S off or starts again.
func drawn_s(now_s: float) -> float:
	if not known():
		return NAN
	var due_s: float = now_s - quickest_s() - _delay_s
	var passed_s: float = maxf(now_s - _drawn_at_s, 0.0)
	if not is_finite(_drawn_s) or absf(due_s - _drawn_s - passed_s) > JUMP_S:
		_drawn_s = due_s
	else:
		_drawn_s += passed_s
		var back: float = SLEW_BACK if _drawn_s > _heard_s else SLEW
		_drawn_s += clampf(due_s - _drawn_s, -passed_s * back, passed_s * SLEW)
	_drawn_at_s = maxf(now_s, _drawn_at_s)
	return _drawn_s


## The quickest the line has brought a state lately: its arrival minus its own time, INF before the first.
func quickest_s() -> float:
	return minf(_quickest_s, _quickest_before_s)


## How far behind the quickest state the drawing stays, in seconds.
func delay_s() -> float:
	return _delay_s


## The time starts again from the next state; what is known of the line (its waits) stays.
func start_again() -> void:
	_quickest_s = INF
	_quickest_before_s = INF
	_span_from_s = -INF
	_newest_s.clear()
	_heard_s = -INF
	_drawn_s = NAN


# `wait_s`: from a state's own time to the arrival of the next one, less the quickest state: how far
# behind the drawing had to be to have the next one in hand in time.
func _count_wait(wait_s: float) -> void:
	if _waits.size() < WAITS_KEPT:
		_waits.append(wait_s)
	else:
		_waits[_next_wait] = wait_s
	_next_wait = (_next_wait + 1) % WAITS_KEPT
	if _next_wait % WAITS_A_LOOK != 0:
		return
	var in_order: PackedFloat64Array = _waits.duplicate()
	in_order.sort()
	var last_in_time: int = mini(ceili(in_order.size() * IN_TIME_SHARE), in_order.size()) - 1
	_delay_s = clampf(in_order[last_in_time], least_s, DELAY_MAX_S)
