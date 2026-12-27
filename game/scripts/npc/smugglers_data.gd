class_name SmugglersData
extends Resource
## los-lancheros (npcs-dialogue "The smugglers"): what makes a standing NPC the smugglers of a
## go-fast boat. One file per NPC, game/resources/npc_smugglers_<npc id>.tres, beside its NpcData.
## Every number of their landing, their sight, the deal and the robbery is here.

const PATH: String = "res://resources/npc_smugglers_%s.tres"

## They turn up on this share of runs (rolled once from the run seed).
@export_range(0.0, 1.0) var chance: float = 0.3
## The day phases their boat is beached; at any other time it is out at sea and they are not there.
@export var ashore_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.NIGHT]
## They see a visible player within this many tiles.
@export var sight_tiles: float = 5.0
## Whether the first player they see is offered the deal (else robbed): this share of runs, rolled
## from the run seed and the island, unless the party holds someone they deal with.
@export_range(0.0, 1.0) var deal_chance: float = 0.5
## A living player of one of these backgrounds in the party means the deal, always (a Músico).
@export var deal_backgrounds: Array[StringName] = []
## A companion of one of these NPC ids with the party means the deal, always (El Chino).
@export var deal_companions: Array[StringName] = []
## lo-que-acaba-de-pasar: nobody who has just landed is seen for this many seconds, and nobody is hailed when
## less than this is left of the night: there is time to read where one is, and to answer them.
@export var landing_s: float = 6.0
@export var dawn_s: float = 20.0
## la-ultima-lectura: somebody who has just heard their offer has this long to think it over: they wait for the answer
## past dawn, and never longer than this into the day.
@export var offer_wait_s: float = 45.0
## A robbery: the players they saw are robbed this many seconds after the call.
@export var rob_s: float = 4.0
## A player this many tiles from them when the robbery falls has got away.
@export var run_tiles: float = 8.0
## The run flag the deal sets: the next crossing is towed, and the flag is spent (LancheroTow).
@export var tow_flag: StringName = &"lancheros_tow"
## The share of the next crossing's length the tow covers (its start is skipped).
@export_range(0.0, 0.9) var tow_cut: float = 0.6
## A crossing is never towed shorter than this many seconds: the tow covers what this leaves of its
## share, and only a crossing already this short loses its worst beat instead.
@export var tow_min_left_s: float = 20.0
## el-fardo (npcs-dialogue "The bale's owners come looking"): a crew with this run flag turns up only
## in a run where the flag is set (the bale taken), instead of rolling `chance`. Empty: the roll.
@export var comes_for_flag: StringName = &""
## el-fardo: the run flag set when they leave after meeting the party (paid, robbed, nobody left to
## rob, or dawn after being seen); with it set they never turn up again. Empty: none.
@export var met_flag: StringName = &""
## el-fardo ("The bale's owners: rob or trade"): the deal's price is one of this item instead of
## everything carried. Empty: everything but keepsakes and secret things.
@export var price_item: StringName = &""

static var _cache: Dictionary[StringName, SmugglersData] = {}


## The smugglers file of NPC `id`, or null: that NPC is no smuggler.
static func of(id: StringName) -> SmugglersData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as SmugglersData if ResourceLoader.exists(path) else null
	return _cache[id]


## Whether they turn up in the run of `run_seed`: one roll, the same on every ask.
func turns_up(run_seed: int, id: StringName) -> bool:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, String(id), "lancheros"])
	return dice.randf() < chance


## Whether the roll of the run of `run_seed` on island number `index` is the deal (else the
## robbery), before the party's own people are counted.
func rolls_deal(run_seed: int, id: StringName, index: int) -> bool:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, String(id), index, "trato"])
	return dice.randf() < deal_chance


## Whether they are ashore in `phase`.
func ashore(phase: DataEnums.DayPhase) -> bool:
	return ashore_phases.has(phase)


## lo-que-acaba-de-pasar: whether enough is left of their stay ashore at `time_of_day_s` to begin with somebody.
func has_time(time_of_day_s: float) -> bool:
	return ashore(DayClock.phase_at(fposmod(time_of_day_s + dawn_s, DayClock.DAY_S)))
