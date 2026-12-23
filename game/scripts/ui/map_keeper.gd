class_name MapKeeper
extends Node
## el-mapa (ui-shell "What the map remembers", "The charts chart the island", "Nothing secret on
## the map"): what this peer's player knows of the island they stand on, for the run menu's map
## page. A child named MapKeeper of the session, made on first ask (the run HUD asks when it is
## bound, so the map fills in from the landing) and kept across crossings (the island keeper keeps it
## when an island's furniture goes); never an autoload, it ends with its session.
## Every `scan_s` it marks as seen the cells within the tuning's tiles of this peer's own player (by
## the time of day), and, while that player carries an item that reveals layouts (the charts), it
## marks every other cell of the island as charted, except on a secret island. A new island starts a
## blank memory. It reads the island every peer builds from its seed and this peer's own player:
## it sends nothing, changes nothing of the run, and each peer's map is its own player's. The same
## with exactly one player offline. A test steps it by hand (`step`) or gives it an island (`use`).

## What one cell is to the map: not known, shown by the charts only, or seen.
enum Known {
	UNSEEN,
	CHARTED,
	SEEN,
}

const NODE_NAME: StringName = &"MapKeeper"
## The session's island keeper, by name (its script loads the island's scenes, which load the HUD's).
const TRAVEL_PATH: NodePath = ^"Travel"
const LAYOUT_PROPERTY: StringName = &"layout"
const BUILT_PROPERTY: StringName = &"built"
## Landmark kinds, the tuning's mark names.
const RAFT: StringName = &"raft"
const BENCH: StringName = &"bench"
const SHELTER: StringName = &"shelter"
const WATER: StringName = &"water"
const POOL: StringName = &"pool"
const PALM: StringName = &"palm"
const SIGN: StringName = &"sign"

var session: CoopSession = null
var tuning: MapTuning = MapTuning.standard()
## The island the memory is of (null: none), and its layout file.
var layout: IslandLayout = null
var layout_data: IslandLayoutData = null
## Whether the charts showed this island (the page says so).
var charted: bool = false
## la-gente-del-cayo: whether someone who knows it showed this island, not the charts.
var guided: bool = false

## One Known per cell, row by row.
var _known: PackedByteArray = PackedByteArray()
var _scan_left_s: float = 0.0
## A test's island: `step` then never looks for the session's.
var _pinned: bool = false


## The keeper of `of_session`, made on first ask. Null without a session.
static func of(of_session: CoopSession) -> MapKeeper:
	if of_session == null or not is_instance_valid(of_session):
		return null
	var keeper := of_session.get_node_or_null(NodePath(NODE_NAME)) as MapKeeper
	if keeper == null:
		keeper = MapKeeper.new()
		keeper.name = NODE_NAME
		keeper.session = of_session
		of_session.add_child(keeper)
	return keeper


func _process(delta: float) -> void:
	_scan_left_s -= delta
	if _scan_left_s > 0.0:
		return
	_scan_left_s = maxf(tuning.scan_s, 0.05)
	step()


## A test's island: the memory is of `built` from now on, blank. Pinned, `step` keeps to it; not
## pinned, the next `step` goes back to the session's own island with a blank map, as a crossing does.
func use(built: IslandLayout, data: IslandLayoutData, pinned: bool = true) -> void:
	_pinned = pinned
	_reset(built, data)


## One look: follow the island the session stands on, fill in round this peer's player and, with
## the charts carried, chart the rest.
func step() -> void:
	if not _pinned:
		var island: Object = _island()
		var built: IslandLayout = island.get(BUILT_PROPERTY) as IslandLayout if island != null else null
		if built != layout:
			_reset(built, island.get(LAYOUT_PROPERTY) as IslandLayoutData if island != null else null)
	if layout == null:
		return
	var body: PlayerBody = viewer()
	if body == null or body.left_island or body.meters == null or body.meters.dead:
		return
	var phase: DataEnums.DayPhase = session.climate.phase if session != null and session.climate != null else DataEnums.DayPhase.DAY
	see(body.cell(), tuning.seen_tiles(phase))
	if carries_charts(body):
		chart()
	elif is_guided():
		guided = true
		chart()


## This peer's own player, or null.
func viewer() -> PlayerBody:
	if session == null or not is_instance_valid(session):
		return null
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id())
	return body if is_instance_valid(body) else null


## Whether `body` carries an item that reveals an island's layout (the charts). The secret pieces
## never do: neither reveals a layout (the broken compass only points the way).
static func carries_charts(body: PlayerBody) -> bool:
	return body != null and body.inventory != null and body.inventory.capability_slot(DataEnums.Capability.REVEAL_LAYOUT) >= 0


## la-gente-del-cayo (ui-shell "Someone drew you the island"): whether someone who knows this island showed
## it to the party: the run flag the tuning names for its chain is set (every peer has the run's flags).
func is_guided() -> bool:
	if session == null or session.run_record == null:
		return false
	var flag: StringName = tuning.guide_flags.get(IslandSource.source_id(layout_data), &"")
	return not flag.is_empty() and session.run_record.has_flag(flag)


## Marks as seen every cell of the island within `tiles` of `center`.
func see(center: Vector2i, tiles: float) -> void:
	if layout == null:
		return
	var reach: int = ceili(maxf(tiles, 0.0))
	var reach_sq: float = tiles * tiles
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			if float(dx * dx + dy * dy) > reach_sq:
				continue
			var at: int = _index(center + Vector2i(dx, dy))
			if at >= 0:
				_known[at] = Known.SEEN


## Marks every cell not seen yet as charted: the charts' whole island. Never on a secret island.
func chart() -> void:
	if layout == null or (layout_data != null and layout_data.secret):
		return
	charted = true
	for at: int in _known.size():
		if _known[at] == Known.UNSEEN:
			_known[at] = Known.CHARTED


## What the map knows of `cell`: UNSEEN outside the island or with no island.
func known_at(cell: Vector2i) -> Known:
	var at: int = _index(cell)
	return _known[at] as Known if at >= 0 else Known.UNSEEN


## How many cells the map knows as at least `least`.
func count_known(least: Known = Known.SEEN) -> int:
	var total: int = 0
	for known: int in Known.values():
		if known >= least:
			total += _known.count(known)
	return total


## The island's landmarks the map knows, each {"kind": StringName, "cell": Vector2i}: the raft's
## site, the bench, shelters and huts, fresh water to drink, tide pools, palms and signs. Never a
## pick-up, a hiding spot, a route's start or a creature.
func landmarks() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if layout == null:
		return found
	var raft: Array[Vector2i] = [layout.raft_site]
	_add(found, RAFT, raft)
	var bench: Array[Vector2i] = [layout.workbench]
	_add(found, BENCH, bench)
	var roofs: Array[Vector2i] = layout.shelter_cells.duplicate()
	roofs.append_array(layout.hut_cells)
	_add(found, SHELTER, roofs)
	_add(found, WATER, layout.drink_spots)
	_add(found, POOL, layout.tide_pools)
	_add(found, PALM, layout.palms)
	var signs: Array[Vector2i] = []
	for entry: Dictionary in layout.signs:
		signs.append(entry.get("cell", Vector2i(-1, -1)) as Vector2i)
	_add(found, SIGN, signs)
	return found


func _add(found: Array[Dictionary], kind: StringName, cells: Array[Vector2i]) -> void:
	for cell: Vector2i in cells:
		if cell.x >= 0 and known_at(cell) != Known.UNSEEN:
			found.append({"kind": kind, "cell": cell})


func _reset(built: IslandLayout, data: IslandLayoutData) -> void:
	layout = built
	layout_data = data
	charted = false
	guided = false
	_known = PackedByteArray()
	if layout != null:
		_known.resize(maxi(layout.size.x, 0) * maxi(layout.size.y, 0))
		_known.fill(Known.UNSEEN)


func _index(cell: Vector2i) -> int:
	if layout == null or cell.x < 0 or cell.y < 0 or cell.x >= layout.size.x or cell.y >= layout.size.y:
		return -1
	return cell.y * layout.size.x + cell.x


# The session's island node, by name (null with no island keeper or no island).
func _island() -> Object:
	if session == null or not is_instance_valid(session):
		return null
	var travel: Node = session.get_node_or_null(TRAVEL_PATH)
	if travel == null:
		return null
	var island: Variant = travel.get(&"island")
	return island as Object if is_instance_valid(island) else null
