class_name BoatmanData
extends Resource
## el-lanchero (npcs-dialogue "The boatman's dead motor"): what makes a standing NPC a boatman who
## needs parts. One file per boatman, game/resources/npc_boatman_<npc id>.tres, beside the NPC's
## own NpcData. Every number of the favour, of his leaving and of the tow is here.

const PATH: String = "res://resources/npc_boatman_%s.tres"

## Item ids he takes as a part. An id the content does not have is skipped, so a part another
## change adds later can be listed here before it exists.
@export var accepted_parts: Array[StringName] = []
## Parts that fix the motor, of any accepted kind.
@export var parts_needed: int = 3
## A heavy find (one that is dragged, never carried in an inventory) of an accepted kind counts
## when it lies within this many tiles of him, and each is worth this many parts.
@export var heavy_reach_tiles: float = 3.0
@export var heavy_part_worth: int = 2
## Parts the host scatters over his island when he is stood, one pick-up each.
@export var scatter_parts: Array[StringName] = []
## A scattered part lies at least this many tiles from him.
@export var scatter_min_tiles: float = 5.0
## He leaves when dusk starts, but never sooner than this many seconds after the party lands.
@export var min_stay_s: float = 150.0
## lo-que-acaba-de-pasar: and never sooner than this many seconds after somebody first talks to him.
@export var talk_stay_s: float = 90.0
## He calls to hurry once, when this many seconds are left.
@export var hurry_s: float = 60.0
## The run flag the fixed motor sets: the next crossing is towed, and the flag is spent.
@export var tow_flag: StringName = &"lanchero_tow"
## The share of the next crossing's length the tow covers (its start is skipped).
@export_range(0.0, 0.9) var tow_cut: float = 0.35
## A crossing is never towed shorter than this many seconds: the tow covers what this leaves of its
## share, and only a crossing already this short loses its worst beat instead.
@export var tow_min_left_s: float = 20.0
## What he leaves at his feet when he goes with some parts but not enough.
@export var consolation_item: StringName = &""
@export var consolation_count: int = 1

static var _cache: Dictionary[StringName, BoatmanData] = {}


## The boatman file of NPC `id`, or null.
static func of(id: StringName) -> BoatmanData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as BoatmanData if ResourceLoader.exists(path) else null
	return _cache[id]


## Whether he takes item `id` as a part.
func accepts(id: StringName) -> bool:
	return accepted_parts.has(id)
