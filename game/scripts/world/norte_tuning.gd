class_name NorteTuning
extends Resource
## el-norte: the numbers and lines of the reefs' own clock, only in res://resources/norte_tuning.tres
## (the script has no defaults, like SquallPressureTuning). On an island at ramp stage `from_stage`
## or later, the sea builds the longer the party waits there with a raft on the beach (the stay
## la-vigilancia counts, CreatureWorld.stay_s): a level comes at each of `after_s`, the local player
## says its line, and the crossing out of that island is rolled that many ramp stages rougher. From
## `cloud_from_level` the sky closes over: no sun for a solar still or a drying rack, and the screen
## greys by `cloud_tint`. A new island starts calm. All numbers are provisional until a playtest.

const PATH: String = "res://resources/norte_tuning.tres"

## The first ramp stage (Journey.stage of the island) whose sea builds: 1 is island 3, the first reef.
@export var from_stage: int
## Seconds of stay with a raft on the beach at which each level comes, rising: level 1 at the first.
@export var after_s: Array[float]
## How much later every threshold comes for each player past the first, as a share of it (a bigger
## party has more mouths to water and more to gather before it can go): 0.25 puts four players'
## levels at 1.75 times the seconds. 0 for the same clock at every party size.
@export var party_stretch: float
## Ramp stages the crossing out of the island is rolled with on top of the island's own stage, per
## level (the first entry is level 1's), never falling.
@export var crossing_stages: Array[int]
## The level from which the norte's grey sky gives a solar still and a drying rack no sun (0: never).
@export var cloud_from_level: int
## What the grey sky multiplies into the sky's CanvasModulate colour (drawing only).
@export var cloud_tint: Color

@export_group("Telling")
## The cue played once as a level comes, and how far below its own level.
@export var sound_id: StringName
@export var sound_db: float
## Seconds the spoken line stays over the player.
@export var line_s: float
## What the local player says as each level comes, one per level; es and en pair by index.
@export var lines_es: PackedStringArray
@export var lines_en: PackedStringArray
## de-noche-no-hay-sol: what they say instead when the sky closes over (`cloud_from_level`) at night, with no
## sun to lose until the morning.
@export var night_line_es: String
@export var night_line_en: String
## The weather window's short text while each level holds, one per level.
@export var hints_es: PackedStringArray
@export var hints_en: PackedStringArray

static var _standard: NorteTuning = null


## The game's tuning, loaded once.
static func standard() -> NorteTuning:
	if _standard == null:
		_standard = load(PATH) as NorteTuning
		if _standard == null:
			_standard = NorteTuning.new()
	return _standard


## How many levels there are.
func levels() -> int:
	return after_s.size()


## The level after `stay_s` seconds of stay with a raft on the beach, on an island at ramp `stage`,
## for a party of `players`: 0 before the first threshold and on every island before `from_stage`.
func level_for(stay_s: float, stage: int, players: int = 1) -> int:
	if stage < from_stage:
		return 0
	var stretch: float = 1.0 + maxf(party_stretch, 0.0) * maxi(players - 1, 0)
	var level: int = 0
	for after: float in after_s:
		if stay_s + 0.0001 >= after * stretch:
			level += 1
	return level


## Seconds of stay still to go, from `stay_s`, before `level` comes on an island at ramp `stage` for a
## party of `players`: 0 once it has come, INF when it never comes (before `from_stage`, or a level
## past the last threshold). Bots read it the way a person reads the norte's first line.
func seconds_to(level: int, stay_s: float, stage: int, players: int = 1) -> float:
	if level <= 0:
		return 0.0
	if stage < from_stage or level > after_s.size():
		return INF
	var stretch: float = 1.0 + maxf(party_stretch, 0.0) * maxi(players - 1, 0)
	return maxf(after_s[level - 1] * stretch - stay_s, 0.0)


## Seconds of stay still to go before the grey sky (`cloud_from_level`); INF when it never comes.
func seconds_to_clouds(stay_s: float, stage: int, players: int = 1) -> float:
	if cloud_from_level <= 0:
		return INF
	return seconds_to(cloud_from_level, stay_s, stage, players)


## The ramp stages a crossing out of an island at norte `level` adds (0 at level 0).
func stages_at(level: int) -> int:
	if level <= 0 or crossing_stages.is_empty():
		return 0
	return maxi(crossing_stages[mini(level, crossing_stages.size()) - 1], 0)


## Whether the sky is grey enough at `level` that a solar still and a drying rack count no sun.
func clouds(level: int) -> bool:
	return cloud_from_level > 0 and level >= cloud_from_level


## What the local player says as `level` comes, in `locale` (English falls back to Spanish); "" at 0.
func line(level: int, locale: String = Habla.locale) -> String:
	return _pick(lines_es, lines_en, level, locale)


## Whether `level` closes the sky over a player who sees no sun now, at night: said in other words.
func closes_at_night(level: int, night: bool) -> bool:
	return night and level == cloud_from_level and not night_line_es.is_empty()


## The first of those words, in `locale`.
func night_line(locale: String = Habla.locale) -> String:
	return night_line_en if locale == "en" and not night_line_en.is_empty() else night_line_es


## The weather window's text while `level` holds, in `locale`; "" at 0.
func hint(level: int, locale: String = Habla.locale) -> String:
	return _pick(hints_es, hints_en, level, locale)


func _pick(es: PackedStringArray, en: PackedStringArray, level: int, locale: String) -> String:
	if level <= 0 or es.is_empty():
		return ""
	var at: int = mini(level, es.size()) - 1
	if locale == "en" and at < en.size() and not en[at].is_empty():
		return en[at]
	return es[at]
