class_name MareaRoja
extends Resource
## la-marea-roja: the red tide (docs/BESTIARY.md weather events). On `chance` of runs, rolled from
## the run seed alone, the islands of `families` (the reefs) carry it for the whole stay: the host
## sets the run flag `FLAG` as such an island lays its pick-ups and clears it on any other island,
## and the run flags reach every client. Seafood reads the flag through its own data (a poison
## effect gated on FLAG_SET marea_roja: oysters, raw and cooked fish, lobster, conch), so crabs,
## eggs, coconuts and fruit stay safe. Each peer's player says one line when the flag turns on
## (MareaWatch). Seed 0 (an island as drawn, the tests' runs) never has it. Numbers only in
## res://resources/marea_roja.tres.

const PATH: String = "res://resources/marea_roja.tres"
const FLAG: StringName = &"marea_roja"
const SEED_SALT: int = 0x7e1d0a

## Share of runs with a red tide, 0 to 1.
@export var chance: float
## The chain families whose islands carry it on such a run.
@export var families: Array[DataEnums.ChainFamily]

static var _standard: MareaRoja = null


static func standard() -> MareaRoja:
	if _standard == null:
		_standard = load(PATH) as MareaRoja
	return _standard


## Whether the run of `run_seed` has a red tide (never for seed 0).
func strikes(run_seed: int) -> bool:
	if run_seed == 0 or chance <= 0.0:
		return false
	var dice := RandomNumberGenerator.new()
	dice.seed = run_seed ^ SEED_SALT
	return dice.randf() < chance


## Whether `layout`, on the run of `run_seed`, lies under the red tide: an island of `families`
## (never an off-graph one) on a run it strikes.
func covers(layout: IslandLayoutData, run_seed: int) -> bool:
	return layout != null and not layout.off_graph and families.has(layout.chain_family) and strikes(run_seed)


## Host: sets the run flag on an island the tide covers and clears it anywhere else. Nothing on a
## client (the flag reaches it from the host).
static func mark(session: CoopSession, layout: IslandLayoutData, numbers: MareaRoja = null) -> void:
	if session == null or not session.multiplayer.is_server():
		return
	var tuning: MareaRoja = numbers if numbers != null else standard()
	var run_seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = run_seed_value if run_seed_value is int else 0
	if tuning.covers(layout, run_seed):
		session.run_record.set_flag(FLAG)
	else:
		session.run_record.clear_flag(FLAG)
