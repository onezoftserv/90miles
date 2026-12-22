class_name MapTuning
extends Resource
## el-mapa (ui-shell "The map page", "What the map remembers", "The charts chart the island"): the
## island map's numbers and inks. How far round the player the map fills in by the time of day, how
## often it looks, how the page draws the island (the terrain's inks, from the master palette; the
## charted share's strength; the landmarks' marks) and its words. Data only.

const PATH: String = "res://resources/map_tuning.tres"

## Tiles round the local player the map fills in by day.
@export var seen_tiles_day: float = 10.0
## By dawn and dusk.
@export var seen_tiles_dusk: float = 6.0
## By night.
@export var seen_tiles_night: float = 3.0
## Seconds between the map's looks round the player.
@export var scan_s: float = 0.25
## The largest and smallest square a cell is drawn as on the page (pixels).
@export var cell_px_max: int = 6
@export var cell_px_min: int = 1
## The ink of each terrain on the page; a terrain left out is drawn as the paper.
@export var terrain_inks: Dictionary[DataEnums.Terrain, Color] = {}
## A cell the charts showed but the player has not seen is drawn at this share of its ink.
@export_range(0.0, 1.0) var charted_alpha: float = 0.45
## The marks: the local player, a teammate, the raft's site, the bench, a shelter or hut, fresh
## water to drink, a tide pool, a palm, a sign.
@export var mark_inks: Dictionary[StringName, Color] = {}
## The marks' sizes (pixels, square), by the same names.
@export var mark_px: Dictionary[StringName, int] = {}
## la-gente-del-cayo: chain id -> the run flag that says someone showed the party that whole island.
@export var guide_flags: Dictionary[StringName, StringName] = {}
## The page's words, [es, en] by key.
@export var words: Dictionary[StringName, PackedStringArray] = {}


static func standard() -> MapTuning:
	var loaded := load(PATH) as MapTuning
	return loaded if loaded != null else MapTuning.new()


## The tiles the map fills in round the player in `phase`.
func seen_tiles(phase: DataEnums.DayPhase) -> float:
	match phase:
		DataEnums.DayPhase.NIGHT:
			return seen_tiles_night
		DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DUSK:
			return seen_tiles_dusk
	return seen_tiles_day


## The word `key` in `locale` (Spanish when the English is missing).
func word(key: StringName, locale: String = Habla.locale) -> String:
	var pair: PackedStringArray = words.get(key, PackedStringArray())
	if pair.is_empty():
		return ""
	if locale == "en" and pair.size() > 1 and not pair[1].is_empty():
		return pair[1]
	return pair[0]
