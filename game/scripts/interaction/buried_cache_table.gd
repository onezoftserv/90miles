class_name BuriedCacheTable
extends Resource
## Where buried caches go and what they hold (tool-verbs, island-generation "Buried caches"):
## game/resources/buried_caches.tres. Every number of the feature lives there.

const PATH: String = "res://resources/buried_caches.tres"

## Chance that an island has caches at all.
@export_range(0.0, 1.0) var island_chance: float = 0.6
## The most caches on one island.
@export var max_per_island: int = 1
## Least walk distance in tiles from the first landing cell, so it is found by exploring.
@export var min_walk_tiles: int = 8
## Least Chebyshev distance in tiles to anything else that stands on the island.
@export var clear_tiles: int = 2
## Seconds of holding with nothing that digs in hand.
@export var hand_hold_s: float = 6.0
## Energy the hold costs with nothing that digs in hand.
@export var hand_energy: float = 5.0
## How many rows of `loot` a cache holds (rolled by weight, never the same row twice).
@export var rolls: int = 2
## What a cache may hold.
@export var loot: Array[BuriedLoot] = []

static var _standard: BuriedCacheTable = null


## The game's table, loaded once.
static func standard() -> BuriedCacheTable:
	if _standard == null:
		_standard = load(PATH) as BuriedCacheTable
		if _standard == null:
			_standard = BuriedCacheTable.new()
	return _standard


## The rows a cache holds for `rng`: `rolls` different rows picked by weight, in the order rolled
## (fewer when the table has fewer rows with a weight).
func roll(rng: RandomNumberGenerator) -> Array[BuriedLoot]:
	var left: Array[BuriedLoot] = []
	for row: BuriedLoot in loot:
		if row != null and row.weight > 0.0 and row.count > 0 and not row.item_id.is_empty():
			left.append(row)
	var picked: Array[BuriedLoot] = []
	while picked.size() < rolls and not left.is_empty():
		var total: float = 0.0
		for row: BuriedLoot in left:
			total += row.weight
		var at: float = rng.randf() * total
		var index: int = left.size() - 1
		for i: int in left.size():
			at -= left[i].weight
			if at < 0.0:
				index = i
				break
		picked.append(left.pop_at(index))
	return picked
