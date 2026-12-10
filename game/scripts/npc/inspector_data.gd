class_name InspectorData
extends Resource
## el-inspector (npcs-dialogue "The fisheries inspector"): what makes a standing NPC an inspector.
## One file per inspector, game/resources/npc_inspector_<npc id>.tres, beside the NPC's own
## NpcData. Every number of the inspection, the fine, the bribe and the call is here.

const PATH: String = "res://resources/npc_inspector_%s.tres"

## He turns up on this share of runs (rolled once from the run seed).
@export_range(0.0, 1.0) var chance: float = 0.5
## What is contraband while he stands on the island.
@export var contraband_ids: Array[StringName] = []
## He sees a visible player within this many tiles by day, and this many from dusk to dawn.
@export var sight_tiles_day: float = 6.0
@export var sight_tiles_night: float = 3.0
## A player seen carrying contraband is stopped: this many seconds later he inspects them.
@export var halt_s: float = 6.0
## A stopped player who gets this many tiles from him before the inspection has run.
@export var run_tiles: float = 9.0
## At the inspection he also takes contraband lying within this many tiles of him or of them.
@export var seize_tiles: float = 3.0
## The fine, in trade value: units of the cheapest thing they carry whose stack adds up to it
## (InspectorRules.fine_of).
@export var fine_value: int = 3
## Things of these categories pay the fine only when nothing else carried is worth anything
## (he takes the coconuts before the knife).
@export var fine_last_categories: Array[ItemData.Category] = []
## The bribe, in trade value: units of the item held out that add up to it. It buys the day.
@export var bribe_value: int = 4
## After an inspection he leaves that player alone this long.
@export var calm_s: float = 20.0
## Once somebody has run he signals this often: a noise of this many tiles at his feet, which a
## patrol boat in sight hears by its own noise rule. A bribe or a new day stops it.
@export var signal_every_s: float = 20.0
@export var signal_noise_tiles: float = 12.0
## The NPC whose own lines change while he watches, and the prefix of the states that replace
## them (`watched_chat` in the place of `chat`).
@export var watched_npc_id: StringName = &""
@export var watched_prefix: String = "watched_"

static var _cache: Dictionary[StringName, InspectorData] = {}


## The inspector file of NPC `id`, or null: that NPC inspects nobody.
static func of(id: StringName) -> InspectorData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as InspectorData if ResourceLoader.exists(path) else null
	return _cache[id]


## How far he sees a visible player in `phase`, in tiles.
func sight_tiles(phase: DataEnums.DayPhase) -> float:
	return sight_tiles_day if phase == DataEnums.DayPhase.DAY or phase == DataEnums.DayPhase.DAWN else sight_tiles_night


## Whether he turns up in the run of `run_seed`: one roll, the same on every ask.
func turns_up(run_seed: int, id: StringName) -> bool:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, String(id), "inspector"])
	return dice.randf() < chance
