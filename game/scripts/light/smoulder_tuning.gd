class_name SmoulderTuning
extends Resource
## The numbers of smouldering scrub (smouldering-scrub): game/resources/smoulder_tuning.tres. Every
## peer loads the same file; only the host rolls with it.

const PATH: String = "res://resources/smoulder_tuning.tres"

@export_group("When")
## The first island of the run (1-based) on which scrub may smoulder.
@export var first_island_index: int = 2
## The weather's heat_gain_mult must be at least this (dry heat); a weather that puts fires out
## never lets it start.
@export var min_heat_mult: float = 1.0
## Seconds of midday between two rolls.
@export var check_every_s: float = 30.0
## The chance of one roll when a fire burned on this island.
@export_range(0.0, 1.0) var chance_near_fire: float = 0.2
## The chance of one roll with no fire: dry scrub catching by itself.
@export_range(0.0, 1.0) var chance_random: float = 0.05
## Patches that may start in one day.
@export var max_per_day: int = 1

@export_group("Where")
## The terrains that smoulder.
@export var terrain: Array[DataEnums.Terrain] = [DataEnums.Terrain.SCRUB]
## With a fire's place remembered, the patch starts within this many tiles of one when it can.
@export var near_fire_tiles: float = 6.0
## The patch starts at least this many tiles from every living player...
@export var player_min_tiles: float = 4.0
## ...and, when it can, within this many of one, so the column is seen.
@export var player_max_tiles: float = 16.0

@export_group("The patch")
## Seconds it only smoulders: stamped out within them, nothing comes of it.
@export var window_s: float = 45.0
## Seconds its smoke then stands for a patrol to see (it is smoke like a fire's), unless stamped out.
@export var smoke_s: float = 75.0
## Seconds interact is held to stamp it out.
@export var stamp_hold_s: float = 2.0

static var _standard: SmoulderTuning = null


static func standard() -> SmoulderTuning:
	if _standard == null:
		_standard = load(PATH) as SmoulderTuning
		if _standard == null:
			_standard = SmoulderTuning.new()
	return _standard
