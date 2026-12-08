class_name Journey
extends RefCounted
## Reads the run's journey (la-travesia "The journey"): pure lookups over `journey.tres`, the same
## on every peer, so the HUD, the story and the difficulty ramp agree on where island `index` is.
## Island indexes are 1-based, as in IslandHistory. Nothing here knows the party size.

const PATH: String = "res://resources/journey.tres"

static var _data: JourneyData


## The journey's data (loaded once). Tests may pass their own to `use`.
static func data() -> JourneyData:
	if _data == null:
		_data = load(PATH) as JourneyData
	return _data


## Tests only: reads `other` instead of the shipped file (null restores it).
static func use(other: JourneyData) -> void:
	_data = other


## How many islands a run stops on.
static func island_count() -> int:
	return data().islands.size()


## The island id (a layout or a chain) of island `index`, or empty past the last.
static func island_id(index: int) -> StringName:
	var journey := data()
	if index < 1 or index > journey.islands.size():
		return &""
	return journey.islands[index - 1]


## The island after island `index`, or empty when `index` is the last: leaving it lands the party.
static func next_island(index: int) -> StringName:
	return island_id(index + 1)


## True when leaving island `index` is the final crossing.
static func is_last(index: int) -> bool:
	return index >= island_count()


## Miles from Cuba at island `index`; the total once past the last island (landed).
static func mile_at(index: int) -> int:
	var journey := data()
	if index < 1:
		return 0
	if index > journey.island_miles.size():
		return journey.total_miles
	return journey.island_miles[index - 1]


## Miles from Cuba `progress` (0 to 1) of the way through the crossing that leaves island `index`.
static func mile_between(index: int, progress: float) -> int:
	var from: int = mile_at(index)
	return from + int(round(float(mile_at(index + 1) - from) * clampf(progress, 0.0, 1.0)))


## Miles the crossing that leaves island `index` covers.
static func leg_miles(index: int) -> int:
	return mile_at(index + 1) - mile_at(index)


static func total_miles() -> int:
	return data().total_miles


## The ramp stage of island `index`: 0 on the opening islands, then 1 more per island.
static func stage(index: int) -> int:
	return maxi(0, index - data().ramp_from_index)


## The act (0-based) island `index` belongs to.
static func act(index: int) -> int:
	var starts := data().act_starts
	var found: int = 0
	for i: int in starts.size():
		if index >= starts[i]:
			found = i
	return found


## The name of act `act_index`, in Spanish (`english` false) or English.
static func act_name(act_index: int, english: bool = false) -> String:
	var names := data().act_names_en if english else data().act_names_es
	if act_index < 0 or act_index >= names.size():
		return ""
	return names[act_index]
