class_name CandelaTuning
extends Resource
## la-candela-del-farallon (escape-routes "The cliff fire calls the fishing boat"; guardacostas-stealth
## "The guard sees the cliff fire"; content-data "The cliff fire's data"):
## game/resources/candela_tuning.tres. A lit fire standing on one of `beacon_terrains` is a beacon: the
## fishing boat sees it from anywhere on the island (its route's `sure_when`), and once beacons have
## burned `seen_after_s` of `seen_phases` in all on an island, the guard has seen it too: the host sets
## `seen_flag`, one of the cutter's radio flags (CutterTuning.radio_flags), so the next crossing meets
## the cutter.

const PATH: String = "res://resources/candela_tuning.tres"

## The grounds on which a lit fire is a beacon (the rocky key's cliff tops).
@export var beacon_terrains: Array[DataEnums.Terrain] = []
## The day phases whose seconds the guard counts while a beacon burns.
@export var seen_phases: Array[DataEnums.DayPhase] = []
## Seconds of those phases, in all over a stay and whichever beacon burned them, after which the
## guard has seen the fire.
@export var seen_after_s: float = 20.0
## The run flag set when the guard has seen it (a flag line, one of CutterTuning.radio_flags).
@export var seen_flag: StringName = &""

static var _standard: CandelaTuning = null


## The game's tuning, loaded once.
static func standard() -> CandelaTuning:
	if _standard == null:
		_standard = load(PATH) as CandelaTuning
		if _standard == null:
			_standard = CandelaTuning.new()
	return _standard


## Whether a lit fire on `ground` is a beacon.
func is_beacon_ground(ground: DataEnums.Terrain) -> bool:
	return beacon_terrains.has(ground)


## Whether the seconds of `phase` count toward the guard's notice.
func counts_in(phase: DataEnums.DayPhase) -> bool:
	return seen_phases.has(phase)
