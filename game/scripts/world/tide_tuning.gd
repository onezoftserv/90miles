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

## los-mangles: how many cells of mangrove from the sea the high tide floods (0: none).
@export var mangrove_flood_tiles: int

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

@export_group("Tide pools")
## los-charcos: what each low tide may leave in a tide pool, how many, and the chance per pool per low
## tide (one at a time: a pool still holding its catch gets none). The high tide takes back what is
## left. Duet's difficulty pass tunes the chance.
@export var pool_catch_id: StringName
@export var pool_catch_count: int
@export_range(0.0, 1.0) var pool_catch_chance: float

@export_group("The last tide")
## las-noventa-millas: when the final bar's flood takes a step, as fractions of its chain's
## `time_limit_s`, ascending, the last 1.0 (the bar is gone and the raft leaves with the tide).
@export var flood_at: Array[float]
## The cue each step plays, and how loud.
@export var flood_sound_id: StringName
@export var flood_sound_db: float
## Seconds a step's line stays up.
@export var flood_line_s: float
## What this peer's player says at each step, in order (English falls back to Spanish).
@export var flood_lines_es: PackedStringArray
@export var flood_lines_en: PackedStringArray
## un-texto-a-la-vez: the last step's line to whoever the raft floats off with, in place of its flood_lines entry:
## they read it aboard, with nothing left to choose. A variant with lines of its own has its own (flood_off).
@export var flood_off_es: String
@export var flood_off_en: String
## The weather window's text once each step has come.
@export var flood_hints_es: PackedStringArray
@export var flood_hints_en: PackedStringArray
## la-marea-avisada: the weather window's word before the first step, with the time left ("Marea 6:00").
@export var flood_window_es: String
@export var flood_window_en: String

static var _standard: TideTuning = null


## The game's numbers.
static func standard() -> TideTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as TideTuning
	return _standard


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
	var before: float = 0.0
	for fraction: float in flood_at:
		if fraction <= before or fraction > 1.0:
			found.append("flood_at must ascend inside (0, 1]")
			break
		before = fraction
	if pool_catch_chance > 0.0 and (pool_catch_id.is_empty() or pool_catch_count <= 0):
		found.append("a pool catch with a chance needs an item and a count")
	if not flood_at.is_empty() and not is_equal_approx(flood_at[flood_at.size() - 1], 1.0):
		found.append("flood_at must end at 1.0, the chain's time limit")
	return found


## las-noventa-millas: what this peer's player says as flood step `step` (1-based) comes, in `locale`;
## "" before the first.
func flood_line(step: int, locale: String = Habla.locale) -> String:
	return pick_flood_text(flood_lines_es, flood_lines_en, step, locale)


## la-marea-avisada: the weather window's text `left_s` seconds before the last step, in `locale`: `word`
## (a step's hint) or, with none, the tide's own: "Marea 6:00".
func flood_window(word: String, left_s: float, locale: String = Habla.locale) -> String:
	var seconds: int = maxi(0, ceili(left_s - 0.0001))
	var own: String = Habla.both(flood_window_es, flood_window_en, locale)
	return "%s %d:%02d" % [word if not word.is_empty() else own, seconds / 60, seconds % 60]


## The weather window's text once flood step `step` has come, in `locale`; "" before the first.
func flood_hint(step: int, locale: String = Habla.locale) -> String:
	return pick_flood_text(flood_hints_es, flood_hints_en, step, locale)


## Step `step`'s text (1-based; a step past the list says the last) from `es` and `en`, in `locale`
## (English falls back to Spanish); "" before the first step or with no lines. la-boya: a chain
## variant's own lines are picked the same way (ChainVariantData.flood_text).
static func pick_flood_text(es: PackedStringArray, en: PackedStringArray, step: int, locale: String) -> String:
	if step <= 0 or es.is_empty():
		return ""
	return Habla.of_lists(es, en, mini(step, es.size()) - 1, locale)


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
