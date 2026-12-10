class_name InformerData
extends Resource
## el-chivato (npcs-dialogue "The informer"): what makes a standing NPC an informer. One file per
## informer, game/resources/npc_informer_<npc id>.tres, beside the NPC's own NpcData. Every
## number of the tribute and of the informing is here.

const PATH: String = "res://resources/npc_informer_%s.tres"

## The day's tribute, in trade value: units of the item held out that add up to it.
@export var tribute_value: int = 2
## He notices a visible player within this many tiles by day, and this many from dusk to dawn.
@export var notice_tiles_day: float = 6.0
@export var notice_tiles_night: float = 3.0
## Seconds from the moment he notices the party until he informs, unless he is paid.
@export var grace_s: float = 90.0
## He calls a warning each time this share of the grace is left (falling order).
@export var tell_at: PackedFloat32Array = PackedFloat32Array([0.66, 0.33])
## Once he has informed and is still unpaid, he signals this often: a noise of this many tiles at
## his feet, which a patrol boat in sight hears by its own noise rule.
@export var signal_every_s: float = 20.0
@export var signal_noise_tiles: float = 12.0

static var _cache: Dictionary[StringName, InformerData] = {}


## The informer file of NPC `id`, or null: that NPC informs on nobody.
static func of(id: StringName) -> InformerData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as InformerData if ResourceLoader.exists(path) else null
	return _cache[id]


## How far he notices a visible player in `phase`, in tiles.
func notice_tiles(phase: DataEnums.DayPhase) -> float:
	return notice_tiles_day if phase == DataEnums.DayPhase.DAY or phase == DataEnums.DayPhase.DAWN else notice_tiles_night
