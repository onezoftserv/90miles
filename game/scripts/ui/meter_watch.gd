class_name MeterWatch
extends RefCounted
## Sorts one meter's changes on one body (survival-meters "Hits and drains are told apart", "Jumps
## and cures are told apart"; damage-feedback design D3). A cue feeds it the value it already holds
## once per drawn frame: the host its own simulation, a client what StateSync last set. Nothing is
## sent for it. A loss at least `margin` more than the body's recent steady loss would give in the
## same time is a HIT; any other loss is a DRAIN. A rise at least `margin` above the recent steady
## rise is a JUMP; a slower one is nothing. The first value, a value after `reset()` and every value
## while dead only set where it starts.
## se-te-ve-en-el-cuerpo: a blow is no part of what goes on steadily, or a pinch a second would hide every pinch
## after the first: a HIT leaves the steady rate as it was, and a rate too old is gone for good. Salud has a
## smaller margin of its own for a loss (`of_health`), and a larger one while its body rests.
## Feedback only: it reads, never writes, and draws no random numbers.

enum Change { NONE, HIT, DRAIN, JUMP }

## The rest of a night (RestKeeper) reaches a peer a moment after it is over: its margin holds this long.
const AFTER_REST_S: float = 0.25

## How far past the steady change a change at once must go.
var margin: float = 3.0
## The same for a loss alone, and for a loss while the body rests, when one of a peer's frames can hold a second
## or more of the night's.
var loss_margin: float = 3.0
var rest_loss_margin: float = 3.0
## Seconds without a change in one direction before its steady rate is forgotten.
var forget_s: float = 1.0
## The signed size of the latest HIT (negative) or JUMP (positive), past the steady change.
var last_change: float = 0.0

var _has_base: bool = false
var _last: float = 0.0
var _losses: _Trend = _Trend.new()
var _gains: _Trend = _Trend.new()
var _rests: bool = false
var _since_rest_s: float = INF


## Without a `hit_margin` (or `rest_margin`) a loss has the margin every change has.
func _init(change_margin: float = 3.0, steady_forget_s: float = 1.0, hit_margin: float = 0.0, rest_margin: float = 0.0) -> void:
	margin = change_margin
	forget_s = steady_forget_s
	loss_margin = hit_margin if hit_margin > 0.0 else change_margin
	rest_loss_margin = rest_margin if rest_margin > 0.0 else loss_margin


## se-te-ve-en-el-cuerpo: a watch over one body's Salud. The body, the bars and the ears ask the same one, so a
## blow that is seen is heard and the other way round. It is here and not in HurtCues, which every window of the
## menus reads before the game is there.
static func of_health() -> MeterWatch:
	var cues: HurtCueTuning = HurtCues.tuning()
	return MeterWatch.new(cues.change_margin, cues.steady_forget_s, cues.blow_margin, cues.rest_blow_margin)


## One frame of such a watch: `meters` now.
static func sort_health(watch: MeterWatch, meters: SurvivalMeters, delta: float) -> Change:
	var body := meters.get_parent() as PlayerBody
	return watch.observe(meters.health, meters.dead, delta, body != null and body.rest_state != 0)


## Forgets the body: the next value only sets where it starts (a rebind, a spectate switch).
func reset() -> void:
	_has_base = false
	_losses = _Trend.new()
	_gains = _Trend.new()


## One drawn frame: `value` now, whether the body is dead, the frame's seconds, and whether the body rests.
func observe(value: float, dead: bool, delta: float, resting: bool = false) -> Change:
	var step: float = maxf(delta, 0.0)
	_since_rest_s = 0.0 if resting else _since_rest_s + step
	if resting != _rests:
		# What a second of the night takes says nothing of a second awake.
		_rests = resting
		_losses.rate = 0.0
		_gains.rate = 0.0
	_losses.since_s += step
	_gains.since_s += step
	if dead or not _has_base:
		_has_base = true
		_last = value
		return Change.NONE
	var moved: float = value - _last
	_last = value
	if is_zero_approx(moved):
		return Change.NONE
	if moved < 0.0:
		var hit: float = _losses.sudden(-moved, rest_loss_margin if _since_rest_s < AFTER_REST_S else loss_margin, forget_s)
		if hit > 0.0:
			last_change = -hit
			return Change.HIT
		return Change.DRAIN
	var jump: float = _gains.sudden(moved, margin, forget_s)
	if jump > 0.0:
		last_change = jump
		return Change.JUMP
	return Change.NONE


# The steady change in one direction: its rate per second and the time since its last change.
class _Trend:
	extends RefCounted

	const MIN_STEP_S: float = 0.001

	var rate: float = 0.0
	var since_s: float = 0.0

	# How far `amount` (positive) goes past what the steady rate gives since the last step, when that
	# is at least `margin`; otherwise 0, and `amount` becomes the steady rate.
	func sudden(amount: float, margin: float, forget_s: float) -> float:
		if since_s > forget_s:
			rate = 0.0
		var excess: float = amount - rate * since_s
		var interval: float = since_s
		since_s = 0.0
		if excess >= margin:
			return excess
		rate = amount / maxf(interval, MIN_STEP_S)
		return 0.0
