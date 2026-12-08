class_name MeterTrend
extends RefCounted
## la-travesia, ui-shell "Trend marks on the meters": how fast one meter has moved lately, worked out
## on the peer that draws it from the values its HUD already holds (the host its own simulation, a
## client what StateSync last set), so nothing is sent for it. It keeps the values of the last
## `WINDOW_S` seconds and reads the mean rate across them: slower than `slow_per_s` either way is no
## mark, a fall of `slow_per_s` or more is one arrow down, of `fast_per_s` or more two, and a rise of
## `rise_per_s` or more one arrow up. The thresholds come from the survival tuning (`for_meter`), so
## a retuned drain moves its mark with it. Borrowed idea: Don't Starve Together's rate arrow on each
## gauge (wiki "Sanity", "Health"); DCSS and Brogue show no rate. Feedback only: it reads, never
## writes, and draws no random numbers.

enum Mark { NONE, DOWN, DOWN_FAST, UP }

## The window the rate is read across. Long enough to smooth a client's sync steps, short enough
## that stepping into the sun shows within a few seconds.
const WINDOW_S: float = 3.0
## Less history than this says nothing yet (a fresh bind, a spectate switch).
const MIN_SPAN_S: float = 0.5
## A threshold sits this share under the rate it stands for, so float sums never miss it.
const SLACK: float = 0.9
## Without a tuning (or for a meter it names no rate for, Energía): points per second.
const DEFAULT_SLOW_PER_S: float = 0.1
const DEFAULT_FAST_PER_S: float = 1.0

## Points per second, all positive. INF never marks.
var slow_per_s: float = DEFAULT_SLOW_PER_S
var fast_per_s: float = DEFAULT_FAST_PER_S
var rise_per_s: float = DEFAULT_SLOW_PER_S

var _now_s: float = 0.0
var _times: PackedFloat64Array = PackedFloat64Array()
var _values: PackedFloat64Array = PackedFloat64Array()


## The trend for `meter` with thresholds from `tuning`: one arrow at about the meter's resting drain,
## two at its fast one. Sed: resting, then halfway to the sun's or the swim's drain. Hambre: resting,
## then halfway to working. Salud: a bleed, then half of dying of thirst. Ánimo: a night alone, then
## twice that. Calor: half its rise or fall, and never two arrows.
static func for_meter(meter: DataEnums.Meter, tuning: SurvivalTuning) -> MeterTrend:
	var trend := MeterTrend.new()
	if tuning == null:
		return trend
	match meter:
		DataEnums.Meter.THIRST:
			trend.slow_per_s = tuning.thirst_per_s * SLACK
			trend.fast_per_s = tuning.thirst_per_s * (1.0 + minf(tuning.thirst_sun_factor, tuning.thirst_swim_factor)) / 2.0
		DataEnums.Meter.HUNGER:
			trend.slow_per_s = tuning.hunger_per_s * SLACK
			trend.fast_per_s = tuning.hunger_per_s * (1.0 + tuning.hunger_work_factor) / 2.0
		DataEnums.Meter.HEALTH:
			trend.slow_per_s = tuning.bleeding_health_per_s * SLACK
			trend.fast_per_s = tuning.dry_health_per_s / 2.0
		DataEnums.Meter.MORALE:
			trend.slow_per_s = tuning.morale_alone_night_per_s * SLACK
			trend.fast_per_s = tuning.morale_alone_night_per_s * 2.0
		DataEnums.Meter.HEAT:
			trend.slow_per_s = tuning.heat_fall_per_s / 2.0
			trend.fast_per_s = INF
			trend.rise_per_s = tuning.heat_rise_per_s / 2.0
			return trend
	trend.rise_per_s = trend.slow_per_s
	return trend


## Forgets the body: the next values start a new window (a rebind, a spectate switch, a death).
func reset() -> void:
	_now_s = 0.0
	_times.clear()
	_values.clear()


## One drawn frame: `value` now and the frame's seconds.
func observe(value: float, delta: float) -> void:
	_now_s += maxf(delta, 0.0)
	_times.append(_now_s)
	_values.append(value)
	# Keep one value at or before the window's start, so the rate spans the whole window.
	var drop: int = 0
	while drop + 1 < _times.size() and _times[drop + 1] <= _now_s - WINDOW_S:
		drop += 1
	if drop > 0:
		_times = _times.slice(drop)
		_values = _values.slice(drop)


## Points per second across the window: negative while falling. 0 with too little history.
func rate() -> float:
	if _times.size() < 2:
		return 0.0
	var span: float = _times[_times.size() - 1] - _times[0]
	if span < MIN_SPAN_S:
		return 0.0
	return (_values[_values.size() - 1] - _values[0]) / span


## True while the meter has lost anything across the window (the Ánimo row's "falling").
func falling() -> bool:
	return rate() < -0.0001


## True while the meter has gained anything across the window (the Calor row's "rising").
func rising() -> bool:
	return rate() > 0.0001


func mark() -> Mark:
	var now: float = rate()
	if now <= -fast_per_s:
		return Mark.DOWN_FAST
	if now <= -slow_per_s:
		return Mark.DOWN
	if now >= rise_per_s:
		return Mark.UP
	return Mark.NONE
