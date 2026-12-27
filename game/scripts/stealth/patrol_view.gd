class_name PatrolView
extends RefCounted
## guardacostas-stealth decision 10: what a peer needs to draw a patrol boat from the host's synced
## state. It holds the boat's island loop and light, built from the host's own world on the host and
## from the session's terrain on a client (the same terrain every peer built from the layout), so the
## loop is the same on every peer. A client calls `step_client` each physics frame: in HORIZON, LAP
## and AWAY the boat's clock runs on locally between syncs (the host's value snaps it back at each
## sync) and the pose and beam come from PatrolLoop and Searchlight; in the alert states (the chase and
## the docked boat of guardacostas-capture included) the synced position and beam stand. Never runs a trigger, a spot or an alert, and never emits.

var loop: PatrolLoop = null
var light: Searchlight = null
var patrol: PatrolData = null
var period_s: float = 0.0
## True once the loop is built and valid.
var valid: bool = false

var _tried: bool = false
## Client: the terrain the loop was built from. A joiner builds its run on the first island and
## then travels to the host's, which swaps the session's terrain: the loop is built again then.
var _built_from: TerrainQuery = null


## The view of `creature` (a patrol boat), built now. `valid` is false while its island has no loop
## or no terrain is known yet; `refresh` tries again until a terrain is there.
static func of(creature: Creature) -> PatrolView:
	var view := PatrolView.new()
	view.patrol = creature.data.patrol if creature.data != null else null
	view.refresh(creature)
	return view


## Builds the loop if it is not built yet and a terrain is known. Cheap once tried with a terrain.
func refresh(creature: Creature) -> void:
	if patrol == null or patrol.route_period_s <= 0.0:
		return
	if valid:
		# la-experiencia: a joiner hears the run's level after its first island is built.
		period_s = PatrolLoop.period_s(patrol, PatrolLoop.experiencia_level())
	var built: PatrolLoop = null
	if creature.world != null:
		if valid or _tried:
			return
		_tried = true
		built = creature.world.patrol_loop(patrol)
	else:
		var session: CoopSession = CoopSession.of(creature)
		if session == null or not session.terrain is GridTerrain:
			return
		if session.terrain == _built_from:
			return
		# A new island (or the first one): forget the old loop and build this island's.
		_built_from = session.terrain
		valid = false
		loop = null
		_tried = true
		var terrain := session.terrain as GridTerrain
		built = PatrolLoop.build(terrain, extent_of(terrain), patrol.route_lap_s, patrol.route_offshore_tiles)
	if built == null or not built.valid:
		return
	loop = built
	light = Searchlight.from_patrol(patrol)
	period_s = PatrolLoop.period_s(patrol, PatrolLoop.experiencia_level())
	valid = true


## The grid's size in cells: one past the largest cell it holds.
static func extent_of(terrain: GridTerrain) -> Vector2i:
	var size := Vector2i.ZERO
	for cell: Vector2i in terrain.cells:
		size.x = maxi(size.x, cell.x + 1)
		size.y = maxi(size.y, cell.y + 1)
	return size


## Where the lap starts, in pixels: the point the boat comes from, Vector2.ZERO without a loop.
func start_px() -> Vector2:
	return loop.pose_px(0.0) if valid else Vector2.ZERO


## Client: advances `creature`'s drawn state by `delta` from its synced clock and state. In the alert
## states nothing is derived: the synced position and beam stand.
func step_client(creature: Creature, delta: float) -> void:
	refresh(creature)
	if not valid:
		return
	# la-vigilancia: the period at the boat's synced vigilance level, as the host's brain runs it.
	period_s = patrol.vigil_period_s(creature.vigilance, PatrolLoop.period_s(patrol, PatrolLoop.experiencia_level()))
	if not runs(creature):
		return
	var state: int = creature.state_id
	creature.route_t = fposmod(creature.route_t + delta, period_s)
	if state == PatrolRoute.State.LAP:
		var lap_t: float = clampf(PatrolLoop.lap_time(creature.route_t, patrol.horizon_warning_s), 0.0, loop.lap_s)
		creature.position = loop.pose_px(lap_t)
		creature.beam = light.beam_deg(loop.pose_at(lap_t), loop.centroid, lap_t)
	else:
		creature.position = loop.pose_px(0.0)


## sin-brincos: whether the boat is on its loop, so that its place comes from its clock on every peer. In
## an alert, as at anchor (el-chapuzon), the host's place stands and the clock does not run. hasta-la-lancha: nor does it
## for a boat in sight while the captain's scene plays before the island: the one that has somebody lies still, only the
## host knows which that is, and a client's own clock would sail it on and be set back at every sync.
func runs(creature: Creature) -> bool:
	if not valid or PatrolRoute.is_alert_state(creature.state_id) or creature.state_id == PatrolRoute.State.ANCHORED:
		return false
	var session: CoopSession = CoopSession.of(creature) if creature.state_id == PatrolRoute.State.LAP else null
	return session == null or session.capture == null or not session.capture.plays_ashore()
