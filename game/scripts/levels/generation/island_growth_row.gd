class_name IslandGrowthRow
extends Resource
## reef-growth: one row of the growth table (`res://resources/island_growth.tres`): the size, the
## land, the zones and the walk bands a chain's island has from one ramp stage on. Every field
## replaces the chain template's field of the same name (ChainData "Generation" and "POIs").

## The chain (ChainData id) this row grows.
@export var chain_id: StringName = &""
## The first ramp stage (Journey.stage) the row holds for; the next row of the chain ends it.
@export var from_stage: int = 0

@export_group("Size")
## Columns and rows of the generated grid (at most 128 each, the island text's limit).
@export var grid_size: Vector2i = Vector2i(128, 96)
## Min/max land cells.
@export var land_cells: Vector2i = Vector2i.ZERO
## Min/max land share of the grid (0..1).
@export var land_fraction: Vector2 = Vector2(0.1, 0.3)
## Max distance in tiles from any land tile to water.
@export var max_inland_distance_tiles: int = 16
## Spine length in tiles (min, max).
@export var shape_length_tiles: Vector2i = Vector2i(130, 170)
## Total bend of the spine in degrees (min, max).
@export var shape_bend_degrees: Vector2i = Vector2i(150, 210)
## Half-width of the land round the spine in tiles (min, max).
@export var shape_half_width_tiles: Vector2i = Vector2i(6, 9)
## The spine's turns are spread evenly along it, so it bends as one arc.
@export var shape_even_turns: bool = true
## The shortest spine in tiles kept once it is cut to fit the grid; a shorter one is rerolled.
@export var shape_min_spine_tiles: int = 0

@export_group("Walks")
## Seconds a lone arrival walks to the raft site (min, max).
@export var raft_site_walk_s: Vector2 = Vector2(3.0, 8.0)
## Seconds a lone arrival walks to the farthest land (min, max).
@export var far_end_walk_s: Vector2 = Vector2(25.0, 45.0)
## POI id -> seconds a lone arrival walks to its centre (min, max).
@export var poi_walk_s: Dictionary[StringName, Vector2] = {}
## The least seconds a lone walker needs between the two zone centres lying farthest apart.
@export var poi_spread_walk_s: float = 0.0

@export_group("Zones")
## Min/max zones (POIs) placed.
@export var poi_count: Vector2i = Vector2i(5, 6)
## Zones on every island of this stage (the chain's signature is always one more).
@export var guaranteed_poi_ids: Array[StringName] = []
## The rolled zones: POI id -> its chance (ChainData.rolled_poi_count unset) or its pick weight.
@export var poi_chances: Dictionary[StringName, float] = {}
## How many of the rolled zones an island draws (min, max); (-1, -1) rolls each on its own chance.
@export var rolled_poi_count: Vector2i = Vector2i(-1, -1)

@export_group("Resources")
## islas-grandes: ambient pick-ups this stage lays after the chain's own (appended to
## ChainData.ambient_resources, never replacing them), so a long late reef has more to walk to.
@export var extra_ambient_resources: Array[SpawnEntryData] = []


## The fields a row copies onto the chain, by name.
const FIELDS: Array[StringName] = [
	&"grid_size", &"land_cells", &"land_fraction", &"max_inland_distance_tiles", &"shape_length_tiles",
	&"shape_bend_degrees", &"shape_half_width_tiles", &"shape_even_turns", &"shape_min_spine_tiles", &"raft_site_walk_s", &"far_end_walk_s", &"poi_walk_s", &"poi_spread_walk_s",
	&"poi_count", &"guaranteed_poi_ids", &"poi_chances", &"rolled_poi_count",
]
