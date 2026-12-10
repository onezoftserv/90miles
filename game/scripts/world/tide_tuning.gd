class_name TideTuning
extends Resource
## The numbers of the tides and of the low-tide chamber (mareas), only in
## res://resources/tide_tuning.tres (the script has no defaults, like DayCycleTuning). All are
## provisional until a playtest. Loaded when asked for, never preloaded.

const STANDARD_PATH: String = "res://resources/tide_tuning.tres"

@export_group("Turns")
## The seconds since dawn at which the tide turns, ascending, an even count inside one day: with
## four of them a day has two lows and two highs.
@export var turns_s: Array[float]
## Whether the tide is low at dawn (before the day's first turn).
@export var low_at_dawn: bool
## Seconds before a turn in which the mark and the water show it coming, in steps.
@export var warn_s: float
## How many steps the coming turn is shown in.
@export var warn_steps: int

@export_group("Band")
## How many cells of shallows from the beach the low tide uncovers.
@export var band_tiles: int

@export_group("Chamber")
## Cells of the cave's inner chamber.
@export var chamber_cells: int
## How far from the cave's shade the chamber may lie, in tiles (both ends included).
@export var chamber_min_tiles: int
@export var chamber_max_tiles: int
## Seconds of holding to search the chamber's cache.
@export var cache_hold_s: float
## How many different rows the cache holds.
@export var cache_rolls: int
@export var cache_loot: Array[TideLoot]

@export_group("Caught by the tide")
## What a player standing in the chamber when it floods loses at once, per meter (negative).
@export var caught_meters: Dictionary[DataEnums.Meter, float]
## The chance the water takes what the player has in hand, and how many units of it. What it takes
## is left floating in the chamber.
@export_range(0.0, 1.0) var sweep_chance: float
@export var sweep_units: int


## The game's numbers.
static func standard() -> TideTuning:
	return load(STANDARD_PATH) as TideTuning


## What is wrong with the turns: empty when they are sound.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if turns_s.size() % 2 != 0:
		found.append("turns_s needs an even count, or the tide at dawn would differ from day to day")
	var last: float = -1.0
	for turn: float in turns_s:
		if turn <= last or turn < 0.0 or turn >= DayClock.DAY_S:
			found.append("turns_s must ascend inside one day")
			break
		last = turn
	return found


## `rolls` different rows of the cache's loot, by weight.
func roll_cache(rng: RandomNumberGenerator) -> Array[TideLoot]:
	var left: Array[TideLoot] = []
	for row: TideLoot in cache_loot:
		if row != null and row.weight > 0.0 and row.count > 0 and not row.item_id.is_empty():
			left.append(row)
	var picked: Array[TideLoot] = []
	while picked.size() < cache_rolls and not left.is_empty():
		var total: float = 0.0
		for row: TideLoot in left:
			total += row.weight
		var at: float = rng.randf() * total
		var index: int = left.size() - 1
		for i: int in left.size():
			at -= left[i].weight
			if at < 0.0:
				index = i
				break
		picked.append(left.pop_at(index))
	return picked
