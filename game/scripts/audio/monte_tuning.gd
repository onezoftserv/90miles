class_name MonteTuning
extends Resource
## el-monte-suena: the numbers of the place beds (MonteAmbience, ShoreEar), saved as
## res://resources/monte_tuning.tres. Sound only: nothing here is read by the simulation.

const STANDARD_PATH: String = "res://resources/monte_tuning.tres"

@export_group("Loops")
## Sound bank loop ids. An id the bank does not list stays silent.
@export var surf_id: StringName = &"surf"
@export var monte_id: StringName = &"monte"
@export var lagoon_id: StringName = &"laguna"

## cada-cayo-suena: the beds of single grounds (the mangrove's, the cliff's), beside the three above.
@export var beds: Array[PlaceBed] = []

@export_group("Listening")
## Tiles around the listener that are read (a square of this half-width).
@export var reach_tiles: int = 12
## The terrains that are sea (their edge is the shore), still water and growth.
@export var sea_terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS]
@export var lagoon_terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.BRACKISH]
@export var green_terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.SCRUB, DataEnums.Terrain.MANGROVE, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CASUARINA]

@export_group("Surf")
## The surf is at its full level within `surf_near_tiles` of the sea and gone at `surf_far_tiles`.
@export var surf_near_tiles: float = 1.5
@export var surf_far_tiles: float = 11.0
@export_range(0.0, 1.0, 0.01) var surf_level: float = 1.0
## los-rincones: what of the surf reaches a listener who stands on one of these grounds, 0 to 1: inside a hull it
## comes through the plates, and no wave breaks on a buoy's deck. A ground not listed lets all of it through.
@export var surf_shares: Dictionary[DataEnums.Terrain, float] = {}
## The sea this far to one side (the pull of every sea tile in reach, nearer ones more) is heard
## fully from that side, at `pan_max`.
@export_range(0.05, 1.0, 0.01) var pan_full_lean: float = 0.6
@export_range(0.0, 1.0, 0.01) var pan_max: float = 0.85
## The side moves in steps of this, so a still listener's bed does not shimmer.
@export_range(0.01, 0.5, 0.01) var pan_step: float = 0.05

@export_group("Inland")
## Growth within this many tiles is counted; the bed is full when `green_full_share` of those
## tiles are growth.
@export var green_tiles: int = 3
@export_range(0.01, 1.0, 0.01) var green_full_share: float = 0.3
@export_range(0.0, 1.0, 0.01) var monte_level: float = 1.0
## The bed's level is multiplied by this at night (the cicada sleeps; the night loop has the crickets).
@export_range(0.0, 1.0, 0.01) var monte_night_factor: float = 0.45

@export_group("Lagoon")
@export var lagoon_near_tiles: float = 1.5
@export var lagoon_far_tiles: float = 7.0
@export_range(0.0, 1.0, 0.01) var lagoon_level: float = 1.0


## The surf's level for a listener `tiles` from the nearest sea tile (INF: none in reach).
func surf_at(tiles: float) -> float:
	if not is_finite(tiles):
		return 0.0
	return surf_level * clampf(inverse_lerp(surf_far_tiles, surf_near_tiles, tiles), 0.0, 1.0)


## What is left of the surf for a listener who stands on `ground`.
func surf_through(ground: DataEnums.Terrain) -> float:
	return surf_shares.get(ground, 1.0)


## The side the surf is heard from for the sea's `lean` (ShoreEar.Reading.sea_lean), in steps.
func surf_pan(lean: Vector2) -> float:
	var side: float = clampf(lean.x / pan_full_lean, -1.0, 1.0) * pan_max
	return snappedf(side, pan_step)


## The inland bed's level for a `share` of growth around the listener.
func monte_at(share: float, night: bool) -> float:
	var full: float = monte_level * clampf(share / green_full_share, 0.0, 1.0)
	return full * monte_night_factor if night else full


## The lagoon's level for a listener `tiles` from the nearest still-water tile.
func lagoon_at(tiles: float) -> float:
	if not is_finite(tiles):
		return 0.0
	return lagoon_level * clampf(inverse_lerp(lagoon_far_tiles, lagoon_near_tiles, tiles), 0.0, 1.0)


## What is wrong with the numbers, one line each; empty when they are sound.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if surf_id == &"" or monte_id == &"" or lagoon_id == &"":
		found.append("a loop id is empty")
	if reach_tiles < 1 or green_tiles < 1 or green_tiles > reach_tiles:
		found.append("reach_tiles and green_tiles must be at least 1, green_tiles within reach")
	if sea_terrains.is_empty():
		found.append("no terrain is sea")
	if surf_far_tiles <= surf_near_tiles or lagoon_far_tiles <= lagoon_near_tiles:
		found.append("each far distance must be beyond its near distance")
	if surf_far_tiles > float(reach_tiles) or lagoon_far_tiles > float(reach_tiles):
		found.append("a bed is heard no further than the reach read")
	for share: float in surf_shares.values():
		if share < 0.0 or share > 1.0:
			found.append("what a ground lets through of the surf is a share")
	for bed: PlaceBed in beds:
		if bed == null or bed.id == &"" or (bed.terrains.is_empty() and bed.only_on.is_empty()):
			found.append("a ground's bed needs a loop, and a ground or an island")
		elif bed.far_tiles <= bed.near_tiles or bed.far_tiles > float(reach_tiles):
			found.append("%s must fade out beyond its near distance and within the reach read" % bed.id)
	return found
