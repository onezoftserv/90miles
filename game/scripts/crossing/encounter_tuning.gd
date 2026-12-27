class_name EncounterTuning
extends Resource
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada): one thing met on the water, in
## game/resources/encounter_<piece_id>.tres, listed in the crossing tuning's `encounters`. It
## floats down a lane as a flotsam piece of the same id that is no item: taken (a hold from the deck,
## a swimmer's touch), every rider's Ánimo rises and the rider who took it gets one of `gifts`; left
## to drift past the vessel, every rider's Ánimo falls by `sorrow`. Every number and word is here.

## The encounter's id in the crossing tuning's flotsam table (weight 0 there).
@export var piece_id: StringName = &""
## Chance that a vessel's crossing meets it, plus the step for each Journey.stage of the island left.
@export_range(0.0, 1.0) var chance: float = 0.1
@export var stage_chance: float = 0.0
## desde-el-cayo: never on a crossing that leaves an island before this one (its place in the journey: 1 the
## sandbar, 2 the coast cay). Not a Journey.stage, which is 0 on both.
@export_range(1, 12) var from_island: int = 2
## What floats down the lane (drawing only).
@export var float_sprite: Texture2D = null
## Ánimo every rider gains when it is taken, and loses when it drifts past untaken.
@export var cheer: float = 10.0
@export var sorrow: float = 10.0
## What the rider who took it gets: one of these, picked by the crossing (empty: nothing).
@export var gifts: Array[StringName] = []
## How long each line shows.
@export var line_s: float = 3.5
## Spanish then English: its name in the grab prompt; the line every rider reads when it is taken;
## the line when it drifts past. Each line in as many ways (LineWays: pairs, flattened).
@export var piece_name: PackedStringArray = PackedStringArray()
@export var taken_line: PackedStringArray = PackedStringArray()
@export var lost_line: PackedStringArray = PackedStringArray()
## lo-que-acaba-de-pasar: what the libreta writes on the island it was brought to (empty: nothing).
@export var landed_note: PackedStringArray = PackedStringArray()
## nadie-va-solo: whoever is pulled aboard rides to the next landing, drawn in this look (NpcLookData) among the
## companions, and keeps the riders company; empty: nobody stays aboard (a turtle swims off).
@export var rides_as: StringName = &""

@export_group("Sounds")
## lo-que-trae-la-mar: heard once from where it is as it comes into sight, from whoever takes it, and as it is
## left behind (SeaSigns; empty: nothing). Sound only.
@export var sight_sound_id: StringName = &""
@export var taken_sound_id: StringName = &""
@export var lost_sound_id: StringName = &""
## recien-llegao: what they talk with, and how high, where a line of theirs stands in quotes; empty: their `crew_npc`'s
## own instrument, or none. The words start this long after the line is up, so that a hail is heard first.
@export var talk_sound_id: StringName = &""
@export var talk_pitch: float = 1.0
@export var talk_after_s: float = 0.0

@export_group("Another raft")
## la-balsa-de-al-lao: the line as it comes into sight (empty: none).
@export var sight_line: PackedStringArray = PackedStringArray()
## a-su-hora: somebody in trouble, gone in a few seconds: that call goes before a danger already told that is still
## far. Any other waits until no danger has the row.
@export var needs_help: bool = false
## Hailed from the deck's rail on its side as long as it is in sight, never fished out: it stays on the
## sea and rows on.
@export var hailed: bool = false
## The grab prompt's id in hud_text.tres (empty: the grab's own).
@export var prompt_id: StringName = &""
## The group whose people are drawn aboard (BalserosData; the run's own), instead of `float_sprite`.
@export var crew_npc: StringName = &""
## Rolled last on dice of its own, so no other draw of the plan moves.
@export var own_dice: bool = false
## Its lanes, as (nearest, farthest) tiles from the deck's middle; zero is the flotsam's.
@export var lanes: Vector2i = Vector2i.ZERO
## How it goes once the run did something: the first whose flag is set.
@export var moods: Array[EncounterMood] = []


## The chance a crossing that leaves the journey's island `left` at ramp `stage` meets it.
func chance_at(stage: int, left: int) -> float:
	if left < from_island:
		return 0.0
	return clampf(chance + stage_chance * maxi(stage, 0), 0.0, 1.0)


## The mood of a run whose flags `record` keeps, or null.
func mood_in(record: RunRecord) -> EncounterMood:
	if record == null:
		return null
	for mood: EncounterMood in moods:
		if mood != null and record.has_flag(mood.flag):
			return mood
	return null


## The encounter in `tuning` whose piece is `piece_id`, or null.
static func of(tuning: CrossingTuning, piece_id: StringName) -> EncounterTuning:
	for encounter: EncounterTuning in tuning.encounters:
		if encounter != null and encounter.piece_id == piece_id:
			return encounter
	return null
