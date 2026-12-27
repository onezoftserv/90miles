class_name LightTuning
extends Resource
## The numbers of carried, set-down and raft lights and of the night's darkness (la-chismosa):
## game/resources/light_tuning.tres. Every peer loads the same file; only the host burns fuel.

const PATH: String = "res://resources/light_tuning.tres"

@export_group("Lights")
## The items that are lights, one row each.
@export var kinds: Array[LightKind] = []
## The day phases in which a light is lit (and burns fuel).
@export var lit_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.NIGHT]
## The raft fitting (a VESSEL_UPGRADE recipe id) that is a lamp on a beached raft.
@export var raft_fitting_id: StringName = &"raft_farol"
## The light a beached raft with that fitting gives (it burns no fuel).
@export var raft_kind: LightKind = null

@export_group("Darkness (drawing only)")
## The day phases in which a player's screen is dark away from light.
@export var dark_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.NIGHT]
## Tiles round the local player that stay clear with no light at all (eyes used to the dark).
@export var night_sight_tiles: float = 2.5
## How dark the rest is, 0 (not at all) to 1 (black).
@export_range(0.0, 1.0) var darkness: float = 0.8
## Tiles over which the dark comes on at the edge of a light, in hard steps.
@export var edge_tiles: float = 1.5
## How many hard steps that edge has.
@export var edge_steps: int = 3
## mar-de-luna: at sea the night is moonlit (Don't Starve Together's full moon, wiki "Moon Cycle/DST",
## lights the night enough to move without fire): a rider's screen is this dark, with this much night
## sight round them, instead of the island's.
@export_range(0.0, 1.0) var sea_darkness: float = 0.45
@export var sea_night_sight_tiles: float = 6.0
## mar-de-luna: what comes down the lanes glints in the dark: a rock, debris or floating piece clears
## this many tiles past its half width; the cutter lights its hull and, every `beam_glint_step_tiles`,
## the band its beam lays down the sea.
@export var glint_tiles: float = 0.75
@export var beam_glint_step_tiles: float = 1.25
## Seconds all of the dark takes to come on or lift at its fastest: on landing, on putting to sea.
@export var fade_s: float = 6.0
## se-te-ve-en-el-cuerpo: seconds the night sight of who died among others takes to go down, in LightEase's steps.
@export var last_light_s: float = 1.0
## el-tiempo-se-ve-venir: the night comes down slowly (NightFall): over the last `dusk_s` of dusk to
## `dusk_share` of its darkness, over the first `close_s` of the night to all of it, and it opens again
## over the first `open_s` of dawn. Eyes get used to it: with no light a player sees `dusk_sight_tiles`
## round them as night begins, down to the night's own sight at the end of `close_s`.
@export var dusk_s: float = 20.0
@export_range(0.0, 1.0) var dusk_share: float = 0.25
@export var close_s: float = 20.0
@export var open_s: float = 12.0
@export var dusk_sight_tiles: float = 6.0
## A lit fire clears this many tiles; 0 uses the fire's company radius.
@export var fire_light_tiles: float = 0.0

static var _standard: LightTuning = null


## The game's file, loaded once.
static func standard() -> LightTuning:
	if _standard == null:
		_standard = load(PATH) as LightTuning
		if _standard == null:
			_standard = LightTuning.new()
	return _standard


## The row for the item `id`, or null when that item is no light.
func kind_of(id: StringName) -> LightKind:
	if id.is_empty():
		return null
	for kind: LightKind in kinds:
		if kind != null and kind.item_id == id:
			return kind
	return null


## Whether lights are lit in `phase`.
func is_lit_phase(phase: DataEnums.DayPhase) -> bool:
	return lit_phases.has(phase)
