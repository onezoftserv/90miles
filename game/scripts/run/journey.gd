class_name Journey
extends RefCounted
## Reads the run's journey (la-travesia "The journey"): pure lookups over `journey.tres`, the same
## on every peer, so the HUD, the story and the difficulty ramp agree on where island `index` is.
## Island indexes are 1-based, as in IslandHistory. Nothing here knows the party size.

const PATH: String = "res://resources/journey.tres"
## los-rumbos: the dice the offers are dealt from (IslandSeeds), a stream of their own, so the deal
## moves no island's generation.
const OFFERS_CHAIN: StringName = &"journey"
const OFFERS_STAGE: StringName = &"rumbos"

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


## los-rumbos: the stop of island `index` as a pool, or null where the journey is a line (no stops,
## not one stop per island, or past the journey).
static func stop(index: int) -> JourneyStopData:
	var journey := data()
	if index < 1 or index > journey.islands.size() or journey.stops.size() != journey.islands.size():
		return null
	return journey.stops[index - 1]


## los-rumbos: every island the stop of `index` may hold, the main line first and then the stop's
## other options in their order; the main line alone on a line; empty past the journey.
static func pool(index: int) -> Array[StringName]:
	var main: StringName = island_id(index)
	if main.is_empty():
		return []
	var found: Array[StringName] = [main]
	var at := stop(index)
	if at != null:
		for option: StringName in at.options:
			if not option.is_empty() and not found.has(option):
				found.append(option)
	return found


## los-rumbos: whether island `index` may hold `id` (it is in the stop's pool).
static func holds(index: int, id: StringName) -> bool:
	return not id.is_empty() and pool(index).has(id)


## los-rumbos: the islands run `run_seed` is offered at the stop of `index`, first the one a party
## heads for when it chooses nothing. The stop's `offered` distinct options are drawn by weight (in
## thousandths, no float decision) without replacement from the stop's own dice, the SHA-256 of the
## seed and the index (IslandSeeds), so every peer deals the same with nothing sent, whatever the
## party chose before (Dungeon Crawl's `create_brentry`: the game's seed deals which branch pair a
## game sees). Run seed 0 (tests, dev scenes) is the island as drawn: the main line first, then the
## pool in order. A line's stop offers its main line alone; past the journey, nothing.
## el-reparto: a chain two stops' pools hold is offered at one of them at most in a run. The stops are
## dealt in order from the first, and a stop's deal leaves out every chain an earlier stop's deal
## offered, unless it is the stop's own main line (Dungeon Crawl deals each branch one entry depth a
## game). Still the seed and the index alone: a choice at one fork changes nothing a later one offers.
static func offers(index: int, run_seed: int) -> Array[StringName]:
	if island_id(index).is_empty():
		return []
	var before: Array[StringName] = []
	var dealt: Array[StringName] = []
	for at: int in range(1, index + 1):
		dealt = _deal(at, run_seed, before)
		for option: StringName in dealt:
			if not before.has(option):
				before.append(option)
	return dealt


# The deal of the stop of `index` for `run_seed`, leaving out the chains in `before` (those earlier
# stops' deals offered) but its own main line.
static func _deal(index: int, run_seed: int, before: Array[StringName]) -> Array[StringName]:
	var main: StringName = island_id(index)
	var at := stop(index)
	var choices: Array[StringName] = []
	for option: StringName in pool(index):
		if option == main or not before.has(option):
			choices.append(option)
	if at == null or choices.size() <= 1:
		return [main]
	var wanted: int = clampi(at.offered, 1, choices.size())
	if run_seed == 0:
		return choices.slice(0, wanted)
	var rest: Array[StringName] = []
	var weight: Dictionary[StringName, int] = {}
	for option: StringName in choices:
		var k: int = at.options.find(option)
		var thousandths: int = roundi((at.weight_of(k) if k >= 0 else 1.0) * 1000.0)
		if thousandths > 0:
			rest.append(option)
			weight[option] = thousandths
	var rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, index, OFFERS_CHAIN, 0, OFFERS_STAGE)
	var dealt: Array[StringName] = []
	while dealt.size() < wanted and not rest.is_empty():
		var total: int = 0
		for option: StringName in rest:
			total += weight[option]
		var draw: int = rng.randi_range(0, total - 1)
		for k: int in rest.size():
			draw -= weight[rest[k]]
			if draw < 0:
				dealt.append(rest.pop_at(k))
				break
	if dealt.is_empty():
		dealt.append(main)
	return dealt


## los-rumbos: whether run `run_seed` is offered more than one island at the stop of `index`.
static func is_fork(index: int, run_seed: int) -> bool:
	return offers(index, run_seed).size() > 1


## los-rumbos: the player-visible name of island `id` (a handmade layout or a chain) in `locale`, as
## its content file names it; the id itself when the catalog knows neither.
static func island_name(id: StringName, locale: String = Habla.locale) -> String:
	var catalog: ContentCatalog = GameState.content
	if catalog != null:
		for kind: StringName in [&"islands", &"chains"]:
			var entry := catalog.get_entry(kind, id) as ContentData
			if entry != null:
				return entry.get_display_name(locale)
	return String(id)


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
