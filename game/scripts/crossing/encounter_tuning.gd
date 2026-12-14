class_name EncounterTuning
extends Resource
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada): one thing met on the water, in
## game/resources/encounter_<piece_id>.tres, listed in the crossing tuning's `encounters`. It
## floats down a lane as a flotsam piece of the same id that is no item: taken (a hold from the deck,
## a swimmer's touch), every rider's Ánimo rises and the rider who took it gets one of `gifts`; left
## to drift past the vessel, every rider's Ánimo falls by `sorrow`. Every number and word is here.

## The encounter's id in the crossing tuning's flotsam table (weight 0 there).
@export var piece_id: StringName = &""
## Chance that a vessel's crossing meets it, plus the step for each Journey.stage of the island
## left; never on a crossing left from a stage below `min_stage`.
@export_range(0.0, 1.0) var chance: float = 0.1
@export var stage_chance: float = 0.0
@export var min_stage: int = 1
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
## the line when it drifts past.
@export var piece_name: PackedStringArray = PackedStringArray()
@export var taken_line: PackedStringArray = PackedStringArray()
@export var lost_line: PackedStringArray = PackedStringArray()


## The chance a crossing left from `stage` meets it.
func chance_at(stage: int) -> float:
	if stage < min_stage:
		return 0.0
	return clampf(chance + stage_chance * maxi(stage, 0), 0.0, 1.0)


## The encounter in `tuning` whose piece is `piece_id`, or null.
static func of(tuning: CrossingTuning, piece_id: StringName) -> EncounterTuning:
	for encounter: EncounterTuning in tuning.encounters:
		if encounter != null and encounter.piece_id == piece_id:
			return encounter
	return null
