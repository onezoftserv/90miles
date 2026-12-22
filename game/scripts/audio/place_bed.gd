class_name PlaceBed
extends Resource
## cada-cayo-suena (audio "Each island has its own bed"): the ambience of one kind of ground, heard near
## it: a row of MonteTuning.beds, played by MonteAmbience beside the surf, the inland bed and the lagoon.

## The sound bank's loop.
@export var id: StringName = &""
## The grounds it belongs to.
@export var terrains: Array[DataEnums.Terrain] = []
## Full within `near_tiles` of the nearest cell of them, gone at `far_tiles` (within the reach read).
@export var near_tiles: float = 1.5
@export var far_tiles: float = 9.0
## Its level by day (dawn and dusk too) and at night.
@export_range(0.0, 1.0, 0.01) var day_level: float = 1.0
@export_range(0.0, 1.0, 0.01) var night_level: float = 1.0
## It is the sea on that ground (waves on a cliff): multiplied by how near the sea is, and heard from
## the sea's side.
@export var of_the_sea: bool = false


## Its level for a listener `tiles` from its nearest ground (INF: none in reach).
func level_at(tiles: float, night: bool) -> float:
	if not is_finite(tiles):
		return 0.0
	return (night_level if night else day_level) * clampf(inverse_lerp(far_tiles, near_tiles, tiles), 0.0, 1.0)
