class_name HeavyTable
extends Resource
## Where heavy finds lie and how they are carried (lo-pesao, player-movement "Heavy loads",
## island-generation "Heavy finds"): game/resources/heavy_loads.tres. Every number of the feature
## lives there.

const PATH: String = "res://resources/heavy_loads.tres"

## Chance that an island of a listed family has heavy finds at all.
@export_range(0.0, 1.0) var island_chance: float = 0.7
## The most heavy finds rolled on one island.
@export var max_per_island: int = 1
## The island families that get them (the reefs).
@export var families: Array[DataEnums.ChainFamily] = [DataEnums.ChainFamily.REEF]
## The ground one may lie on.
@export var terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH]
## Least walk distance in tiles from the first landing cell.
@export var min_walk_tiles: int = 8
## Least Chebyshev distance in tiles to anything else that stands on the island.
@export var clear_tiles: int = 2
## How fast two carriers move it, as a share of their own walking speed.
@export_range(0.05, 1.0) var pair_speed_factor: float = 1.0
## The most players on one load.
@export var max_carriers: int = 2
## A lone carrier's load trails this far behind them, in tiles.
@export var follow_gap_tiles: float = 0.5
## A carrier further than this from the load lets go, in tiles.
@export var drop_reach_tiles: float = 2.0
## The host sends a carried load's position at most this often.
@export var send_every_s: float = 0.1
## A load left this close to the raft when it launches rides with it to the next island, in tiles.
@export var cargo_reach_tiles: float = 2.0
## The most loads a raft takes along.
@export var raft_cargo: int = 1
## What may lie there.
@export var rows: Array[HeavyRow] = []

static var _standard: HeavyTable = null


## The game's table, loaded once.
static func standard() -> HeavyTable:
	if _standard == null:
		_standard = load(PATH) as HeavyTable
		if _standard == null:
			_standard = HeavyTable.new()
	return _standard


## The row of `item_id`, or null: whether an item is a heavy find.
func row_for(item_id: StringName) -> HeavyRow:
	for row: HeavyRow in rows:
		if row != null and row.item_id == item_id:
			return row
	return null


## One row by weight for `rng`, or null with none.
func roll(rng: RandomNumberGenerator) -> HeavyRow:
	var total: float = 0.0
	var live: Array[HeavyRow] = []
	for row: HeavyRow in rows:
		if row != null and row.weight > 0.0 and not row.item_id.is_empty():
			live.append(row)
			total += row.weight
	if live.is_empty():
		return null
	var at: float = rng.randf() * total
	for row: HeavyRow in live:
		at -= row.weight
		if at < 0.0:
			return row
	return live[live.size() - 1]
