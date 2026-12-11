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
@export var drain_factor_per_level: float = 0.97
## The drain factor never falls under this.
@export var min_drain_factor: float = 0.76
## Seconds the downed timer and a solo last stand gain per level.
@export var downed_s_per_level: float = 5.0
## Seconds the coast guard's loop gains per level.
@export var patrol_s_per_level: float = 10.0
## Extra units per level on every island of the journey (never the secret cay), by item id.
## An item the island lays no pick-up of gets none, except the coconut, which goes on the palms.
@export var island_extra_items: Dictionary[StringName, int] = {&"driftwood": 1, &"coco": 1}
## The item whose extra units go on the palms when the island has any.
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


## The line for `level` in `locale`; "" with no lines.
func level_line(level: int, locale: String = "es") -> String:
	var lines: PackedStringArray = level_lines_en if locale.begins_with("en") and not level_lines_en.is_empty() else level_lines_es
	if lines.is_empty():
		return ""
	return lines[clampi(level, 0, lines.size() - 1)]
