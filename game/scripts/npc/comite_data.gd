class_name ComiteData
extends Resource
## comite-del-cayo (npcs-dialogue "The Comité's post"): what makes a standing NPC the keeper of a
## neighbourhood watch post. One file per keeper, game/resources/npc_comite_<npc id>.tres, beside
## the NPC's own NpcData and its trader file. Every number of the porch light is here.

const PATH: String = "res://resources/npc_comite_%s.tres"

## The watch by the informer's own rules (el-chivato): `notice_tiles_night` is the reach of the
## porch light (lit whenever that reach is above 0: from dusk to dawn), `notice_tiles_day` stays
## 0 (by day the post is a shop), then the grace, the warnings and the signals. Its tribute is
## not used: nobody pays the post.
@export var watch: InformerData
## Seen and then out of the light this long before the grace ends, the keeper lets it go.
@export var forget_s: float = 10.0
## Where the lamp hangs from the keeper's feet, in tiles.
@export var lamp_offset_tiles: Vector2 = Vector2(1.0, 0.0)
## The light on the ground (drawing only), calm and once somebody has been seen.
@export var light_color: Color = Color(1.0, 0.9, 0.55, 0.22)
@export var alarm_color: Color = Color(1.0, 0.55, 0.35, 0.3)

static var _cache: Dictionary[StringName, ComiteData] = {}


## The post file of NPC `id`, or null: that NPC keeps no post.
static func of(id: StringName) -> ComiteData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as ComiteData if ResourceLoader.exists(path) else null
	return _cache[id]


## The reach of the porch light in `phase`, in tiles; 0 while it is off.
func light_tiles(phase: DataEnums.DayPhase) -> float:
	return watch.notice_tiles(phase) if watch != null else 0.0


func lit(phase: DataEnums.DayPhase) -> bool:
	return light_tiles(phase) > 0.0
