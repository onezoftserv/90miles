class_name ExperienciaTuning
extends Resource
## la-experiencia: every number of the world's easing between runs (endings-progression
## "Experiencia levels"). Saved as game/resources/experiencia_tuning.tres; no number is in code.

## The highest Experiencia level.
@export var max_level: int = 8
## Levels a lost run adds (every player dead, or returned).
@export var levels_per_loss: int = 1
## Levels a landing takes away (the game gets harder again for a champion).
@export var levels_per_win: int = 2
## Thirst and hunger drain is multiplied by this once per level (compounding).
@export var drain_factor_per_level: float = 0.96
## The drain factor never falls under this.
@export var min_drain_factor: float = 0.72
## Seconds the downed timer and a solo last stand gain per level.
@export var downed_s_per_level: float = 5.0
## Seconds the coast guard's loop gains per level.
@export var patrol_s_per_level: float = 10.0
## sin-regalo: the share of what an island of the journey lays of an item (for this party, at this
## stage) that each level adds, by item id: a quarter is three times the island's own at level 8. Rounded
## to the nearest unit per island, so the late islands stay thinner than the early ones at every
## level. An item the island lays none of gets none, and the secret cay gets none.
@export var island_share_per_level: Dictionary[StringName, float] = {&"driftwood": 0.25, &"coco": 0.25}
## la-mano-del-mar: what the sea leaves with the wrack line of the run's last bar, which has wood but no
## rope to mend a raft with: units per level and player by item id, rounded.
@export var last_bar_per_level: Dictionary[StringName, float] = {}
## la-mano-del-mar: the share of every hit on the party's shared raft that a level takes off.
@export var raft_hit_less_per_level: float = 0.0
## la-mano-del-mar: the share of the landing's wear on the raft (CrossingTuning.wear_at) a level takes off.
@export var raft_wear_less_per_level: float = 0.0
## The item the palms hold: they grow by its share of their own coconuts.
@export var palm_item_id: StringName = &"coco"
## la-herencia: the share of the skill XP a run earned that the next run starts with, after a
## loss and after a landing.
@export var carry_share_loss: float = 0.5
@export var carry_share_win: float = 1.0
## la-herencia: carried XP never lifts a skill past this level; only a run's own practice does.
@export var carry_cap_level: int = 3
## The summary's line, by level 0..max_level, Spanish (the last one repeats past the end).
@export var level_lines_es: PackedStringArray = []
## The same in English.
@export var level_lines_en: PackedStringArray = []
## una-meta-a-tu-alcance: the line of level 0 for a player who has landed, whom the sea does know.
@export var landed_line_es: String = ""
@export var landed_line_en: String = ""
## lo-que-acaba-de-pasar: its other ways, in pairs, Spanish then English: each landing reads the next one.
@export var landed_more: PackedStringArray = []
## cuarenta-viajes: what a landing that lowered the level says, one after another, Spanish and English. True of any
## level and of a guest, whose next run may be on somebody else's: they promise nothing.
@export var win_lines_es: PackedStringArray = []
@export var win_lines_en: PackedStringArray = []


## The line for `level` in `locale`; "" with no lines. `landings`: how many runs of this player's have landed.
func level_line(level: int, locale: String = Habla.locale, landings: int = 0) -> String:
	if landings > 0 and level <= 0 and not landed_line_es.is_empty():
		var ways: PackedStringArray = PackedStringArray([landed_line_es, landed_line_en]) + landed_more
		var at: int = posmod(landings - 1, floori(ways.size() / 2.0)) * 2
		return Habla.both(ways[at], ways[at + 1], locale)
	return Habla.of_lists(level_lines_es, level_lines_en, clampi(level, 0, level_lines_es.size() - 1), locale)


## cuarenta-viajes: what this player's landing number `nth` says of the level it lowered, in `locale`; "" with no lines.
## By the landing and not by the level, which comes back to the same number time and again.
func win_line(nth: int, locale: String = Habla.locale) -> String:
	return Habla.of_lists(win_lines_es, win_lines_en, maxi(nth - 1, 0) % maxi(win_lines_es.size(), 1), locale)
