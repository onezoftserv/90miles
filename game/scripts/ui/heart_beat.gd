class_name HeartBeat
extends RefCounted
## con-el-corazon-en-la-boca (audio "A heart beats as life runs out"): when the heart of the body whose meters the HUD
## shows is heard, and how loud. It beats at a breath of the red edge (MetersHud), which is as red as it gets then:
## - While something takes Salud so fast that nothing would be left in `heart_left_s`: every few breaths at first, and
##   every breath from `brink_at` down, louder the less there is.
## - Hurt and with nothing that takes the rest in seconds: a few soft beats after Salud came down there, and silence.
## Never as the body says something else, nor from somebody who is down or dead. It reads and never writes, draws no
## random number, and what it is told comes in the listener's own seconds.

## No beat in this step.
const SILENT: float = -INF

## Whether, as last looked at, nothing would be left in `heart_left_s`: the heart tells of the drain, or is about to.
var ends_soon: bool = false
## Seconds since it last beat, and since it last beat for a life that was running out.
var beat_ago_s: float = INF
var dying_ago_s: float = INF

var _tuning: HurtCueTuning = null
var _low: ThresholdCue = null
# What the drains have taken, as a value that only falls, and so how fast it goes; what a blow takes is no pace.
var _taken: float = 0.0
var _pace := MeterTrend.new()
# The breath the edge was in, the soft beats still to come and since when, and since when the body said nothing.
var _breath: int = 0
var _rest_left: int = 0
var _low_s: float = 0.0
var _quiet_s: float = INF


func _init(tuning: HurtCueTuning) -> void:
	_tuning = tuning
	_low = ThresholdCue.new(tuning.brink_at, tuning.heart_rearm_above)


## Another body from now on: how it is when first seen is no news.
func reset() -> void:
	_low.reset()
	_pace.reset()
	_taken = 0.0
	_breath = 0
	_rest_left = 0
	_quiet_s = INF
	ends_soon = false
	beat_ago_s = INF
	dying_ago_s = INF


## Something that goes on taking Salud took `amount` more.
func lost(amount: float) -> void:
	_taken += amount


## The body has just said something else.
func hush() -> void:
	_quiet_s = 0.0


## One step, `delta` of the listener's seconds after the last: `health` as it is, whether the body is `up` (not down, on
## its last stand or dead) and something is `draining` it, and how long the red edge has been there (0 with none). What
## the beat is played at, over the bank's level, or SILENT.
func step(health: float, up: bool, draining: bool, edge_s: float, delta: float) -> float:
	_quiet_s += delta
	_low_s += delta
	beat_ago_s += delta
	dying_ago_s += delta
	_pace.observe(-_taken, delta)
	var breath: int = floori(edge_s / _tuning.brink_breath_s)
	var begins: bool = breath > _breath
	_breath = breath
	if _low.observe(health):
		_rest_left = _tuning.heart_rest_beats
		_low_s = 0.0
		# The alarm for it speaks now (AlarmSounds).
		hush()
	ends_soon = up and draining and runs_out(health)
	if not up or ends_soon or health > _tuning.brink_at:
		_rest_left = 0
	if not up or not begins or _quiet_s < _tuning.heart_after_s:
		return SILENT
	var db: float = _at_breath(breath, health)
	if db != SILENT:
		beat_ago_s = 0.0
		if ends_soon:
			dying_ago_s = 0.0
	return db


# How loud it beats at `breath`, if it does.
func _at_breath(breath: int, health: float) -> float:
	if ends_soon and health <= _tuning.brink_at:
		return lerpf(_tuning.heart_db.y, _tuning.heart_db.x, clampf(health / _tuning.brink_at, 0.0, 1.0))
	if ends_soon:
		return _tuning.heart_far_db if breath % _tuning.heart_far_breaths == 0 else SILENT
	if _rest_left > 0 and _low_s >= _tuning.heart_rest_after_s:
		_rest_left -= 1
		return _tuning.heart_rest_db
	return SILENT


## Whether nothing would be left of `health` in `heart_left_s`, at the pace the drains take it.
func runs_out(health: float) -> bool:
	return health <= -_pace.rate() * _tuning.heart_left_s
