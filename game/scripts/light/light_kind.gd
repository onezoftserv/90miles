class_name LightKind
extends Resource
## One kind of light (la-chismosa): a row of game/resources/light_tuning.tres, or the light a flare
## gives (bengala, flare_tuning.tres). An item whose id a row names is a light while a player has
## it in hand, or while it lies on the ground when the row says so. Every number of a light is
## here; a new lamp is a row and an item file.

## The ItemData id that is this light; empty for a light that is no item (the raft's lamp, a flare).
@export var item_id: StringName = &""
## Tiles of darkness it clears on a player's screen (drawing only).
@export var light_radius_tiles: float = 3.0
## The crabs (the night raid's, and the beach's own) keep this many tiles from it, as from a fire; 0 holds nobody back.
@export var crab_radius_tiles: float = 0.0
## A patrol in sight makes out a player standing in this light from this many tiles, times the
## patrol's own light_sight_factor (PatrolData); 0 gives nobody away.
@export var seen_tiles: float = 0.0
## Seconds one unit of fuel (one use of the item) lasts while it is lit; 0 burns nothing.
@export var fuel_unit_s: float = 0.0
## Fuel burns this many times as fast under a weather that puts fires out (a squall).
@export var wet_burn_mult: float = 1.0
## Set down, it stays lit where it lies.
@export var burns_on_ground: bool = true
## The colour of its pool (drawing only).
@export var glow: Color = Color(1.0, 0.85, 0.55, 1.0)
