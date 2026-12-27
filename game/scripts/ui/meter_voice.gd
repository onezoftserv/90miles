class_name MeterVoice
extends RefCounted
## One player's spoken meter lines, as pure logic (meter-voices design D2 to D5). Fed that player's
## six meters once per drawn frame, it answers which line set is due, if any: the key of a meter and
## a step ("thirst_50", "heat_25"). A step is due once the meter's wellness is below it; it is then
## said and stays said until the wellness climbs `rearm_margin` above it, so wobbling around a step
## says nothing twice. Between two lines of one player at least `cooldown_s` pass, and between two
## sayings of the same step `repeat_s`; a step that falls due meanwhile, or while the player cannot
## speak, waits and is said afterwards if it still holds. Where several are due the lowest step
## goes first, then the meter with the least wellness. A meter that fell through both steps at once
## speaks of the lower one only.
## Feedback only: it reads values, never writes them, and draws no random numbers.

const METERS: Array[DataEnums.Meter] = [
	DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER, DataEnums.Meter.HEAT,
	DataEnums.Meter.ENERGY, DataEnums.Meter.MORALE, DataEnums.Meter.HEALTH,
]

var tuning: MeterVoiceTuning = null
## el-cuerpo-no-se-repite: the player's look slot, for when their body is gone.
var slot: int = 0
## que-cuadre: whether a step was due at the last look and could not be said yet.
var waits: bool = false
## How many times each step has fallen due.
var said_counts: Dictionary[StringName, int] = {}

var _said: Dictionary[StringName, bool] = {}
var _cooldown_left_s: float = 0.0
var _repeat_left_s: Dictionary[StringName, float] = {}
var _settle_left_s: float = 0.0


func _init(voice_tuning: MeterVoiceTuning) -> void:
	tuning = voice_tuning
	reset()


## The line-set key of `meter` at `threshold`: "thirst_50".
static func key(meter: DataEnums.Meter, threshold: int) -> StringName:
	return StringName("%s_%d" % [meter_name(meter), threshold])


## The lower-case name of `meter` the keys use: "thirst", "hunger", "heat", "energy", "morale", "health".
static func meter_name(meter: DataEnums.Meter) -> String:
	return (DataEnums.Meter.keys()[meter] as String).to_lower()


## How well `meter` stands on `meters`, 100 best: its value, or 100 less the value for heat.
static func wellness(meters: SurvivalMeters, meter: DataEnums.Meter) -> float:
	match meter:
		DataEnums.Meter.THIRST:
			return meters.thirst
		DataEnums.Meter.HUNGER:
			return meters.hunger
		DataEnums.Meter.HEAT:
			return SurvivalMeters.MAX_VALUE - meters.heat
		DataEnums.Meter.ENERGY:
			return meters.energy
		DataEnums.Meter.MORALE:
			return meters.morale
		DataEnums.Meter.HEALTH:
			return meters.health
	return SurvivalMeters.MAX_VALUE


## The six wellness values of `meters`, by meter.
static func read(meters: SurvivalMeters) -> Dictionary[DataEnums.Meter, float]:
	var values: Dictionary[DataEnums.Meter, float] = {}
	for meter: DataEnums.Meter in METERS:
		values[meter] = wellness(meters, meter)
	return values


## Which variant of `count` the saying number `nth` (from 0) picks under `pick_seed`: each one in
## turn, so with 2 or more variants the same one is never said twice running.
static func variant(pick_seed: int, nth: int, count: int) -> int:
	return posmod(pick_seed + nth, count) if count > 0 else -1


## Forgets the player: the next values only set where each step starts.
func reset() -> void:
	_said.clear()
	_repeat_left_s.clear()
	_cooldown_left_s = 0.0
	_settle_left_s = tuning.settle_s if tuning != null else 0.0
	waits = false


## One drawn frame: the wellness `values` by meter, whether the player cannot speak now (`quiet`:
## down, hidden, already speaking) and the frame's seconds. Returns the key due now, or &"".
## un-texto-a-la-vez: with `worst_only` (somebody is talking to them) a step above the lowest one waits as well.
func observe(values: Dictionary[DataEnums.Meter, float], quiet: bool, delta: float, worst_only: bool = false) -> StringName:
	if tuning == null:
		return &""
	var step: float = maxf(delta, 0.0)
	_cooldown_left_s = maxf(_cooldown_left_s - step, 0.0)
	for said_key: StringName in _repeat_left_s:
		_repeat_left_s[said_key] = maxf(_repeat_left_s[said_key] - step, 0.0)
	var settling: bool = _settle_left_s > 0.0
	_settle_left_s = maxf(_settle_left_s - step, 0.0)
	var due_meter: DataEnums.Meter = DataEnums.Meter.NONE
	var due_threshold: int = 0
	var due_value: float = INF
	for meter: DataEnums.Meter in METERS:
		if not values.has(meter):
			continue
		var value: float = values[meter]
		for threshold: int in tuning.thresholds:
			var step_key: StringName = key(meter, threshold)
			if _said.get(step_key, false):
				if value >= float(threshold) + tuning.rearm_margin:
					_said[step_key] = false
				continue
			if value >= float(threshold):
				continue
			if settling:
				_said[step_key] = true
				continue
			if _repeat_left_s.get(step_key, 0.0) > 0.0:
				continue
			if due_meter == DataEnums.Meter.NONE or threshold < due_threshold \
					or (threshold == due_threshold and value < due_value):
				due_meter = meter
				due_threshold = threshold
				due_value = value
	waits = due_meter != DataEnums.Meter.NONE and (quiet or _cooldown_left_s > 0.0 or (worst_only and due_threshold > _lowest()))
	if due_meter == DataEnums.Meter.NONE or waits:
		return &""
	# The step said covers every higher step of the same meter.
	for threshold: int in tuning.thresholds:
		if threshold >= due_threshold:
			_said[key(due_meter, threshold)] = true
	_cooldown_left_s = tuning.cooldown_s
	var due: StringName = key(due_meter, due_threshold)
	_repeat_left_s[due] = tuning.repeat_s
	said_counts[due] = said_counts.get(due, 0) + 1
	return due


## la-ultima-lectura: every step `meter` is under in `values` counts as said without a word: something else has told it
## (a sunstroke, the rain, a thirst that kills). It is said again as any other, once the wellness has climbed back.
func cover(meter: DataEnums.Meter, values: Dictionary[DataEnums.Meter, float]) -> void:
	for threshold: int in tuning.thresholds:
		if values.get(meter, INF) < float(threshold):
			_said[key(meter, threshold)] = true


## la-ultima-lectura: the player has just spoken of something that is no step: the next step waits its cooldown.
func rest() -> void:
	_cooldown_left_s = tuning.cooldown_s


# The step nobody waits on: the lowest there is.
func _lowest() -> int:
	var lowest: int = tuning.thresholds[0]
	for threshold: int in tuning.thresholds:
		lowest = mini(lowest, threshold)
	return lowest
