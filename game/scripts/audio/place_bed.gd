class_name PlaceBed
extends Resource
## cada-cayo-suena (audio "Each island has its own bed"): the ambience of one kind of ground, heard near
## it: a row of MonteTuning.beds, played by MonteAmbience beside the surf, the inland bed and the lagoon.

## The sound bank's loop.
@export var id: StringName = &""
## The grounds it belongs to. Empty: the whole of the islands `only_on` names.
@export var terrains: Array[DataEnums.Terrain] = []
## los-rincones: the islands it is heard on, by the id of a layout, a chain or a chain's variant. Empty: every island.
@export var only_on: Array[StringName] = []
## Full within `near_tiles` of the nearest cell of them, gone at `far_tiles` (within the reach read).
@export var near_tiles: float = 1.5
@export var far_tiles: float = 9.0
## Its level by day (dawn and dusk too) and at night.
@export_range(0.0, 1.0, 0.01) var day_level: float = 1.0
@export_range(0.0, 1.0, 0.01) var night_level: float = 1.0
## It is the sea on that ground (waves on a cliff): multiplied by how near the sea is, and heard from
## the sea's side.
@export var of_the_sea: bool = false


## Whether it is heard on the island that goes by `names`.
func belongs_on(names: Array[StringName]) -> bool:
	return only_on.is_empty() or only_on.any(func(name: StringName) -> bool: return names.has(name))


## Its level for a listener `tiles` from its nearest ground (INF: none in reach).
func level_at(tiles: float, night: bool) -> float:
	var level: float = night_level if night else day_level
	if terrains.is_empty():
		return level
	if not is_finite(tiles):
		return 0.0
	return level * clampf(inverse_lerp(far_tiles, near_tiles, tiles), 0.0, 1.0)
