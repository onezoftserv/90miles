class_name MareaViva
extends Resource
## la-marea-viva: the king tide (docs/BESTIARY.md weather events, "King tide"). On `chance` of runs,
## rolled from the run seed alone, the islands named in `layout_ids` (the sandbar) are under a full
## moon for the whole stay: the host sets the run flag `FLAG` as such an island lays its pick-ups and
## clears it on any other island, and the run flags reach every client. On such an island each day,
## from `from_s` to `until_s` seconds after dawn (half a day, through the midday high water and the
## low that never comes), the whole cay floods: every cell of `flood_cells` reads as shallows on every
## peer (the island's TideKeeper paints it), and on the host what lies on that ground washes away
## (pick-ups, a pit's stash). What stands within `keep_tiles` of a palm, the hut, the bench, the raft's
## site, the chest, a drinking spot or a tide pool stays dry: "hang everything in the palms; climb".
## Each peer's player says one line `warn_s` before it comes (MareaWatch). Seed 0 (an island as drawn,
## the tests' runs) never has it. Numbers only in res://resources/marea_viva.tres.

const PATH: String = "res://resources/marea_viva.tres"
const FLAG: StringName = &"marea_viva"
const SEED_SALT: int = 0x6a7ee5
## The ground the flood covers: sand and the low scrub on it.
const FLOODS: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB]

## Share of runs with a king tide, 0 to 1.
@export_range(0.0, 1.0) var chance: float
## The islands (layout ids) it floods on such a run.
@export var layout_ids: Array[StringName]
## Seconds after dawn the flood comes in.
@export var from_s: float
## Seconds after dawn it goes out again (after from_s, within the day).
@export var until_s: float
## How far round what stands on the island the ground stays dry, in tiles (Chebyshev).
@export var keep_tiles: int
## Seconds before the flood that each player says it is coming.
@export var warn_s: float

static var _standard: MareaViva = null


static func standard() -> MareaViva:
	if _standard == null:
		_standard = load(PATH) as MareaViva
	return _standard


func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if chance < 0.0 or chance > 1.0:
		found.append("marea_viva: chance must be 0 to 1")
	if from_s < 0.0 or until_s <= from_s or until_s > DayClock.DAY_S:
		found.append("marea_viva: the flood must run from_s < until_s within the day")
	if keep_tiles < 0:
		found.append("marea_viva: keep_tiles must not be negative")
	if warn_s < 0.0 or warn_s > from_s:
		found.append("marea_viva: warn_s must be 0 to from_s")
	return found


## Whether the run of `run_seed` has a king tide (never for seed 0).
func strikes(run_seed: int) -> bool:
	if run_seed == 0 or chance <= 0.0:
		return false
	var dice := RandomNumberGenerator.new()
	dice.seed = run_seed ^ SEED_SALT
	return dice.randf() < chance


## Whether `layout`, on the run of `run_seed`, lies under the king tide.
func covers(layout: IslandLayoutData, run_seed: int) -> bool:
	return layout != null and not layout.off_graph and layout_ids.has(layout.id) and strikes(run_seed)


## Whether the flood is in at `time_s` seconds since dawn.
func is_in(time_s: float) -> bool:
	var at: float = fposmod(time_s, DayClock.DAY_S)
	return at >= from_s and at < until_s


## Whether `time_s` lies in the `warn_s` before the flood.
func is_coming(time_s: float) -> bool:
	var at: float = fposmod(time_s, DayClock.DAY_S)
	return at >= from_s - warn_s and at < from_s


## The cells the flood covers on `built`, in reading order: every sand or scrub cell farther than
## `keep_tiles` from what stands on the island. Pure; the same on every peer.
func flood_cells(built: IslandLayout) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if built == null:
		return cells
	var dry: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _standing(built):
		if cell.x < 0:
			continue
		for dx: int in range(-keep_tiles, keep_tiles + 1):
			for dy: int in range(-keep_tiles, keep_tiles + 1):
				dry[cell + Vector2i(dx, dy)] = true
	for cell: Vector2i in built.terrain.cells:
		if FLOODS.has(built.terrain.cells[cell]) and not dry.has(cell):
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return cells


## Host: sets the run flag on an island the king tide covers and clears it anywhere else. Nothing on
## a client (the flag reaches it from the host).
static func mark(session: CoopSession, layout: IslandLayoutData, numbers: MareaViva = null) -> void:
	if session == null or not session.multiplayer.is_server():
		return
	var tuning: MareaViva = numbers if numbers != null else standard()
	var run_seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = run_seed_value if run_seed_value is int else 0
	if tuning.covers(layout, run_seed):
		session.run_record.set_flag(FLAG)
	else:
		session.run_record.clear_flag(FLAG)


# What stands on the island and keeps its ground dry: the palms, the hut, the bench, the raft's site,
# the chest, the drinking spots and the tide pools.
static func _standing(built: IslandLayout) -> Array[Vector2i]:
	var taken: Array[Vector2i] = [built.workbench, built.raft_site, built.chest]
	taken.append_array(built.palms)
	taken.append_array(built.hut_cells)
	taken.append_array(built.shelter_cells)
	taken.append_array(built.tide_pools)
	taken.append_array(built.drink_spots)
	return taken
