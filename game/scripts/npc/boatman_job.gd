class_name BoatmanJob
extends RefCounted
## el-lanchero (npcs-dialogue "The boatman's dead motor", "He leaves at dusk"): one boatman's
## favour in one run. Pure state the host steps: the parts given, whether the motor runs, how long
## he has waited, and when he goes. He leaves when dusk starts (or is already on), never sooner
## than his minimum stay after the party lands, nor than the time he owes whoever has just met him.

const EVENT_HURRY: StringName = &"hurry"
const EVENT_LEFT: StringName = &"left"

var given: int = 0
var fixed: bool = false
var stayed_s: float = 0.0
var hurried: bool = false
var gone: bool = false
## lo-que-acaba-de-pasar: until when, of his own stay, he waits for somebody he has told what he needs.
var kept_until_s: float = 0.0


## Seconds until he leaves at `time_of_day_s` of the day's clock.
func left_s(time_of_day_s: float, data: BoatmanData) -> float:
	return maxf(maxf(data.min_stay_s, kept_until_s) - stayed_s, until_dusk_s(time_of_day_s))


## Somebody has just met him: he told them what he needs, and gives them time to look for it. A
## call to hurry made before that was not for them: he calls once more when that time runs out.
func meet(data: BoatmanData) -> void:
	kept_until_s = maxf(kept_until_s, stayed_s + data.talk_stay_s)
	if data.talk_stay_s > data.hurry_s:
		hurried = false


## Seconds from `time_of_day_s` to the start of dusk; 0 from dusk to dawn.
static func until_dusk_s(time_of_day_s: float) -> float:
	var phase: DataEnums.DayPhase = DayClock.phase_at(time_of_day_s)
	if phase == DataEnums.DayPhase.DUSK or phase == DataEnums.DayPhase.NIGHT:
		return 0.0
	return maxf(DayClock.DUSK_START_S - time_of_day_s, 0.0)


## One step of `delta` seconds at `time_of_day_s`. Returns what happened: a hurry call, once, when
## little time is left; and his leaving.
func step(delta: float, time_of_day_s: float, data: BoatmanData) -> Array[StringName]:
	var events: Array[StringName] = []
	if gone:
		return events
	stayed_s += delta
	var left: float = left_s(time_of_day_s, data)
	if left <= 0.0:
		gone = true
		events.append(EVENT_LEFT)
	elif not hurried and left <= data.hurry_s:
		hurried = true
		events.append(EVENT_HURRY)
	return events


## He is handed `count` parts. Returns how many he takes: no more than the motor still needs.
func take(count: int, data: BoatmanData) -> int:
	if fixed or gone:
		return 0
	var taken: int = clampi(count, 0, maxi(data.parts_needed - given, 0))
	given += taken
	if given >= data.parts_needed:
		fixed = true
	return taken
