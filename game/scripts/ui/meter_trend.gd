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
## flecha-firme (ui-shell "Trend marks on the meters"): an arrow on show stays until the rate is this share of
## what it takes to show it (no less, or the Maestro's own hunger, just under the working one, keeps the two
## arrows of a job that is over). Some drains sit exactly on a threshold (the raft's work, a body that mends), and
## frames of uneven length flipped their arrow several times a second.
const HOLD: float = 0.9
## Without a tuning (or for a meter it names no rate for, Energía): points per second. Two arrows stand for
## the raft's work and for swimming hard, a point a second.
const DEFAULT_SLOW_PER_S: float = 0.1 * SLACK
const DEFAULT_FAST_PER_S: float = 1.0 * SLACK

## Points per second, all positive. INF never marks.
var slow_per_s: float = DEFAULT_SLOW_PER_S
var fast_per_s: float = DEFAULT_FAST_PER_S
var rise_per_s: float = DEFAULT_SLOW_PER_S

var _now_s: float = 0.0
var _times: PackedFloat64Array = PackedFloat64Array()
var _values: PackedFloat64Array = PackedFloat64Array()
# The arrow on show, worked out once for each value it is given.
var _mark: Mark = Mark.NONE


## The trend for `meter` with thresholds from `tuning`: one arrow at about the meter's resting drain,
## two at its fast one. Sed: resting, then halfway to the sun's or the swim's drain. Hambre: resting,
## then halfway to working. Salud: a bleed, then half of dying of thirst. Ánimo: a friend down or a night alone,
## whichever takes less, then twice a night alone; it rises from what a friend's company gives. Calor: a third of
## its rise, which a fire at noon gives in the shade, or half its fall, and never two arrows.
static func for_meter(meter: DataEnums.Meter, tuning: SurvivalTuning) -> MeterTrend:
	var trend := MeterTrend.new()
	if tuning == null:
		return trend
	match meter:
		DataEnums.Meter.THIRST:
			trend.pace_thirst(tuning, false)
		DataEnums.Meter.HUNGER:
			trend.slow_per_s = tuning.hunger_per_s * SLACK
			trend.fast_per_s = tuning.hunger_per_s * (1.0 + tuning.hunger_work_factor) / 2.0 * SLACK
		DataEnums.Meter.HEALTH:
			trend.slow_per_s = tuning.bleeding_health_per_s * SLACK
			trend.fast_per_s = tuning.dry_health_per_s / 2.0
		DataEnums.Meter.MORALE:
			var friend_down: float = PartyTuning.standard().downed_teammate_morale_per_s
			trend.slow_per_s = (minf(tuning.morale_alone_night_per_s, friend_down) if friend_down > 0.0 else tuning.morale_alone_night_per_s) * SLACK
			trend.fast_per_s = tuning.morale_alone_night_per_s * 2.0
			# por-que-se-mueve: company, a cross and a fire lift Ánimo slowly, and it shows that they do.
			trend.rise_per_s = tuning.morale_company_per_s * SLACK
			return trend
		DataEnums.Meter.HEAT:
			trend.slow_per_s = tuning.heat_fall_per_s / 2.0
			trend.fast_per_s = INF
			trend.rise_per_s = tuning.heat_rise_per_s / 3.0 * SLACK
			return trend
	trend.rise_per_s = trend.slow_per_s
	return trend


## Sed's thresholds, for a party's player or, a-solas, for one with nobody else in the run (`MeterContext.lone`), who
## is thirstier at every hour. Measured against a party's rest, a background's own wear on top kept the two arrows of
## the sun on show for ever after, in the shade and asleep.
func pace_thirst(tuning: SurvivalTuning, lone: bool) -> void:
	var rests_per_s: float = tuning.thirst_per_s * (tuning.thirst_lone_factor if lone else 1.0)
	slow_per_s = rests_per_s * SLACK
	fast_per_s = rests_per_s * (1.0 + minf(tuning.thirst_sun_factor, tuning.thirst_swim_factor)) / 2.0 * SLACK
	rise_per_s = slow_per_s


## Forgets the body: the next values start a new window (a rebind, a spectate switch, a death).
func reset() -> void:
	_now_s = 0.0
	_times.clear()
	_values.clear()
	_mark = Mark.NONE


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
	_mark = _next_mark()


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
	return _mark


# The arrow for the rate now, easier on the one already there (HOLD).
func _next_mark() -> Mark:
	var now: float = rate()
	var fast: float = fast_per_s * (HOLD if _mark == Mark.DOWN_FAST else 1.0)
	var slow: float = slow_per_s * (HOLD if _mark == Mark.DOWN or _mark == Mark.DOWN_FAST else 1.0)
	var up: float = rise_per_s * (HOLD if _mark == Mark.UP else 1.0)
	if now <= -fast:
		return Mark.DOWN_FAST
	if now <= -slow:
		return Mark.DOWN
	return Mark.UP if now >= up else Mark.NONE
