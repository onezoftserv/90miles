class_name Crossing
extends Node2D
## The crossing (crossing capability): a vertically scrolling sea with the vessel at its centre,
## entered by a started route's riders. The host owns it: it rolls nothing here (the plan comes in),
## advances the clock, fires the plan's events, throws riders in, drains and drowns swimmers and
## ends the crossing with a CrossingResult. Clients build the same node, receive the plan, the
## rider states and the result, and only show them. Coordinates are absolute: the node sits at
## (0, 0) and the sea at `origin`, far from the island, so riders keep their sync and meters.
## The sea and the deck are drawn by children, `Sea` (CrossingSea) at z -40 and `Deck` (CrossingDeck)
## and `Boards` (CrossingBoards) at z -20, because the node sorts at its own (0, 0) in the y-sorted
## session while its riders are far north of it (art-pass "Draw order by foot position", "Crossing
## look"; design.md T5, T18). They read the crossing every frame and only show; the crossing never
## names them, and freeing them changes nothing it does.
## A board route (vessel-car-board) gives each rider their own board, a 1x2-tile deck in a row
## through the sea's centre, beside a shared vessel of no integrity: `vessel_of` and `deck_rect_of`
## answer per rider, so the raft and the car keep their one shared deck and lashing unchanged.
## crossing-gameplay: riders paddle the vessel sideways (`steer`, a number: the deck never moves and
## the sea slides past it), and rocks and debris come down lanes from the north edge, hitting the
## vessel only where their lane overlaps it and cutting the swimmers they pass over. Debris opens
## leaks that drain the vessel until a rider plugs them; flotsam drifts by for riders to take.

## Host and clients: the crossing ended with this result.
signal ended(result: CrossingResult)

enum Rider {
	ABOARD,
	TIED,
	IN_WATER,
	DEAD,
}

const HOST_ID: int = 1
const TILE_PX: float = 16.0
const SEA_TILES: Vector2i = Vector2i(24, 22)
const DECK_TILES: Vector2i = Vector2i(4, 2)
## A board is one tile wide and two long, nose north (crossing "Per-rider boards").
const BOARD_TILES: Vector2i = Vector2i(1, 2)
## Boards stand in rider order this many tiles apart, centre to centre: a 2-tile gap between them.
const BOARD_STEP_TILES: int = 3
## Where the first crossing's sea starts; each later one sits one sea width to the right.
const ORIGIN_Y_PX: float = -4096.0
const ORIGIN_STEP_PX: float = 1024.0
const SPACING_PX: float = 8.0
## cual-es-cual: how far from one rider of a party to the next, and the most from the first to the last: past it a
## worn raft has lost its boards.
const PARTY_SPACING_PX: float = 14.0
const PARTY_ROW_PX: float = 34.0
## Just outside the deck edge: where a swimmer pushed off the deck ends up.
const EDGE_GAP_PX: float = 1.0
## por-donde-viene-la-ola: two who come up on the same side of a vessel show their heads this far apart.
const SWIM_APART_PX: float = 12.0
## lo-que-falta-por-decir: how much of the sea's top and bottom lies under the HUD (the goal, the crossing's bar
## and its notice; the bag and its line). A swimmer there could not see themself, so nobody swims into it.
const UNDER_HUD_TOP_PX: float = 108.0
const UNDER_HUD_BOTTOM_PX: float = 50.0
const RESYNC_S: float = 1.0
const EPSILON_S: float = 0.000001
const SESSION_SERIAL_META: StringName = &"crossing_serial"
## The highest crossing number a joiner accepts: far more than a run holds, and its sea stays where
## float positions are exact to a fraction of a pixel.
const MAX_SERIAL: int = 1023
## Paddle points sit this far inside each edge of the deck, and this far beside each side of a
## board's centre (crossing "Paddling").
const PADDLE_INSET_PX: float = 6.0
const BOARD_PADDLE_PX: float = 12.0
## The host sends the lateral position at most this often while it changes.
const STEER_SEND_S: float = 0.1
## por-donde-viene-la-ola: a client this little ahead of the host's word waits for it and does not go back.
const CLOCK_WAIT_S: float = 0.25
## por-donde-viene-la-ola: a client's clock moves before anything looks at what the last frame brought (CrossingHits,
## at one more): a piece whose time had come was drawn past its blow, under the planks, for the frame between.
const CLOCK_PRIORITY: int = -22
## A hazard passing a swimmer cuts them when the swimmer is this close to its rect.
const CUT_SLACK_PX: float = 4.0
const SCENE: PackedScene = preload("res://scenes/crossing/crossing.tscn")

# computadora-humilde: the ids of the crossings made and not freed yet, oldest first (_in).
static var _made: Array[int] = []

var route: RouteData
var plan: CrossingPlan
var tuning: CrossingTuning = CrossingTuning.standard()
var integrity: VesselIntegrity = VesselIntegrity.new()
## The fittings on a raft's shared vessel (island-stop): the clavazón's maximum, the defensas' hazard
## factor, the toldo's shade. Empty for every other vessel.
var fittings: Array[StringName] = []
## Board routes: each rider's own board by peer (crossing "Per-rider boards"); empty otherwise.
var boards: Dictionary[int, VesselIntegrity] = {}
## Replaceable: the reef shark (creatures-ai) resolves the shark pass; ScriptedThreats stays as the fallback.
var threats: CrossingThreats = CreatureThreats.new()
var elapsed_s: float = 0.0
# Clients: how far ahead of the host's clock this one stands and waits.
var _wait_s: float = 0.0
# The riders in the water who have been seen off their deck since they went in (`has_come_aboard`).
var _been_out: Dictionary[int, bool] = {}
## el-sargazo, host: the crossing time a sargassum mat lets go of the vessel (0 before any).
var tangled_until_s: float = 0.0
## el-sargazo, host: how many times a rider pulled fish from a mat (tests read it).
var fished: int = 0
var finished: bool = false
var result: CrossingResult
var sea: GridTerrain = GridTerrain.new()
var origin: Vector2 = Vector2.ZERO
## The crossing's number in its session: its node name and where its sea lies.
var serial: int = 0
## Host, la-misma-mar: the seed of this crossing's dice (SeaDice), which its creatures are dealt from too.
var sea_seed: int = 0
## la-balsa-con-nombre: which of the run's rafts this is, if it is one (LaBalsa.name_in): the last one built when
## it left, whatever those ashore build after it. 0 on a peer that joined since: the last one built.
var raft_number: int = 0
## The vessel's lateral position and its paddlers (crossing "Paddling").
var steer: CrossingSteer = CrossingSteer.new()
## The open leaks (crossing "Leaks").
var leaks: CrossingLeaks = CrossingLeaks.new()
## Flotsam taken: beat index -> the peer who took it (crossing "Flotsam").
var taken: Dictionary[int, int] = {}
## Shark passes warned (beat index -> where the fin circles) and shooed (beat index -> true)
## (crossing "Shooing the shark").
var fins: Dictionary[int, Vector2] = {}
var shooed: Dictionary[int, bool] = {}

## coop-hands "Raft stations": the rider on watch at the bow (the vigía), or 0; the beats warned
## early because of one, or by the raft's lamp (beat index -> true); and each achicador's quick-plug window (peer -> the
## crossing time it ends). The host decides all three; clients hold what it sent.
var lookout: int = 0
var early: Dictionary[int, bool] = {}
var bailers: Dictionary[int, float] = {}
## vela-de-lona (crossing "Tarp sail"): a fitted raft's sail: its state, its pace and its points.
var sail: CrossingSail = CrossingSail.new()
## el-rayo-en-el-palo: the lightning of this crossing's squall.
var lightning: SeaLightning = null
## tarp-sail, gulf-stream: the sideways drift of a route that rides a wind or a current.
var drift: CrossingDrift = CrossingDrift.new()
## lo-que-se-lleva-el-mar (crossing "What the sea takes"): what fell from riders' hands and floats.
var overboard: CrossingOverboard = CrossingOverboard.new()
## golpe-de-mar (crossing "Golpe de mar"): who holds on, and the swells that landed.
var swell: CrossingSwell = CrossingSwell.new()
## jalen-parejo: the ropes that hold the shared deck together.
var ropes: CrossingRopes = CrossingRopes.new()
## la-borda: what a rider's walk does at the edge of their deck.
var edge: DeckEdge = DeckEdge.new()
## pesca-de-arrastre (crossing "Stern line"): the shared deck's hand line and the fish on it.
var troll: CrossingTroll = CrossingTroll.new()
## botella-al-mar (crossing "Bottle with a note"): who fished the bottle out.
var bottle: CrossingBottle = CrossingBottle.new()
## el-fardo (crossing "The bale adrift"): who took the bale, and when.
var fardo: CrossingFardo = CrossingFardo.new()
## lo-que-trae-el-mar: which way of its lines this peer shows on this crossing.
var words: LineWays = LineWays.new()
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada): what is met on the water, one
## for each of the tuning's encounters, taken or left behind.
var encounters: Array[CrossingEncounter] = CrossingEncounter.all_for(CrossingTuning.standard())
## fogon-a-bordo (crossing "The fogón at sea"): a raft's tin stove and the pot on it, kept at sea.
var stove: CrossingStove = CrossingStove.new()
## fe-en-la-orilla (crossing "False lights"): the last crossing's lights and what following the
## false ones costs. Every peer works it out alone; nothing is sent.
var fe: FalseShore = FalseShore.new()
## el-guardacostas: the cutter's pass, on a crossing whose plan holds a cutter beat.
var cutter: CrossingCutter = CrossingCutter.new()
## el-estrecho: true once this crossing rides the Strait's current (the final crossing, plan known).
var in_strait: bool = false
## la-corriente: true once this crossing rides the Gulf Stream (one that leaves a mid or far island,
## plan known, its vessel given the push).
var in_stream: bool = false
## un-texto-a-la-vez: whether the plan is known and which current it rides decided: before that the HUD opens
## with nothing, or the line of another crossing flashed for a frame.
var entered: bool = false
## la-farera: true once this crossing rides a Strait lit by Caridad's lamp (the run flag
## EstrechoTuning.beam_flag, read from this peer's copy of the run's flags as the Strait starts).
var lamp_lit: bool = false
## la-jefa-avisa: the index of the tiger's pass in the plan (TigerPass), or -1; every peer holds it
## (the play state's "boss"). `boss_hit` is what it takes unshooed (host).
var boss_pass: int = -1
var boss_hit: float = 0.0

var _session: CoopSession
# Host: seconds each rider has stood at their bow spot, aboard, untied and not paddling.
var _bow_s: Dictionary[int, float] = {}
## Host: the peers that have this crossing, so the only ones sent its messages (crossing-late-join).
var _recipients: Array[int] = []
var _peers: Array[int] = []
## el-salvavidas, the riders clinging to a broken raft's inner tubes (every peer since
## el-que-se-agarra: the play state carries them, for the look).
var _clinging: Dictionary[int, bool] = {}
var _states: Dictionary[int, int] = {}
var _points: Dictionary[int, Interactable] = {}
var _lash: RescuePoint
# a-flote: the point on a broken raft's deck where a rider in the water floats it again.
var _refloat_point: RescuePoint
var _dirty: bool = true
## lo-prometido: the wood for floating the broken raft in the bags of everybody in the water, as the host counts it.
var wood_shared: int = 0
# vale-la-pena, host: the seconds a companion aboard has been at the shared deck's oldest leak.
var _crew_plug_s: float = 0.0
# Host: that leak's id, -1 with none open there.
var _crew_leak: int = -1
var _resync_left_s: float = 0.0
var _scroll_px: float = 0.0
# Events up to this time have fired (a hair past the clock, so 0.1 s steps meet exact times).
var _fired_to_s: float = -1.0
# Host: the rider slot the next single-board hit starts looking from (crossing "Board hits").
var _board_turn: int = 0
var _paddles: Array[RescuePoint] = []
var _steer_send_left_s: float = 0.0
var _steer_sent: float = 0.0
# Host: beat index -> the peers that beat already cut (each hazard cuts a swimmer once).
var _cut: Dictionary[int, Array] = {}
# Leak id -> its plug point; flotsam beat index -> its grab point.
var _plug_points: Dictionary[int, RescuePoint] = {}
var _grab_points: Dictionary[int, RescuePoint] = {}
# Shark pass beat index -> its shoo point.
var _shoo_points: Dictionary[int, RescuePoint] = {}


func _init() -> void:
	process_priority = CLOCK_PRIORITY
	_made = _made.filter(func(id: int) -> bool: return is_instance_id_valid(id))
	_made.append(get_instance_id())


## Builds the crossing for `peer_ids` under `session`. The host rolls and sends the plan; a client
## waits for it. Called on every peer when `IslandRoutes.route_started` fires. fogon-a-bordo: the
## host seeds a fitted raft's stove with `stove_state` (IslandRoutes.departure_stove).
static func launch(session: CoopSession, started: RouteData, peer_ids: Array[int], starting_integrity: float, band: DataEnums.DistanceBand, rng: RandomNumberGenerator, fitted: Array[StringName] = [], stove_state: Dictionary = {}, tiger_hit: float = 0.0) -> Crossing:
	var number: int = next_serial(session)
	session.set_meta(SESSION_SERIAL_META, number + 1)
	var crossing := SCENE.instantiate() as Crossing
	crossing.name = node_name_for(number)
	crossing.sea_seed = rng.seed if rng != null else 0
	crossing.raft_number = LaBalsa.number(session.run_record)
	session.add_child(crossing)
	var rolled: CrossingPlan = null
	if session.multiplayer.is_server():
		# la-travesia "The ramp": the island the party leaves sets the stage, and leaving the journey's
		# last island is the final crossing. A session with no island keeper (tests) rolls stage 0.
		# The keeper is found by its methods, not its class: naming IslandTravel here loads in a cycle
		# (it preloads the island, whose raft reads the routes, which read this class).
		var stage: int = 0
		var final: bool = false
		var sand_ahead: bool = true
		var closes_act: int = -1
		# el-fardo: the island left (1-based) keys the bale's dice, and says who may be met; no keeper, island 1.
		var left_index: int = 1
		for child: Node in session.get_children():
			if child.has_method(&"ramp_stage") and child.has_method(&"is_final_crossing"):
				stage = child.call(&"ramp_stage")
				final = child.call(&"is_final_crossing")
				if child.has_method(&"closes_act"):
					closes_act = child.call(&"closes_act")
				if child.has_method(&"journey_index"):
					left_index = child.call(&"journey_index")
				if child.has_method(&"sand_ahead"):
					sand_ahead = child.call(&"sand_ahead")
				break
		# el-norte: the sea the party waited into on the island it leaves rolls the crossing rougher.
		stage += norte_stages(session)
		rolled = CrossingPlan.roll(started, band, WeatherManager.sky, rng, crossing.tuning, peer_ids.size(), stage, final, left_index)
		# el-lanchero (crossing "The tow"): a tow the party earned cuts this plan and is spent.
		rolled = LancheroTow.applied(rolled, session, crossing.tuning)
		# el-hoyo-azul (crossing "The outboard on the raft"): a fitted outboard pushes the raft over the
		# first stretch too, on its one jug of fuel.
		rolled = MotorPush.applied(rolled, fitted, crossing.tuning)
		# botella-al-mar: a run that already found its bottle meets no other, and the last crossing none.
		# cuento-completo: nor does one that lands on a buoy, where nobody can have planted a pole.
		rolled = CrossingBottle.allowed(rolled, session, crossing.tuning, final or not sand_ahead)
		# el-fardo: set piece 10, the bale adrift, on its own dice; before the cutter's, the Strait's and
		# the tiger's passes, which may clear it from their windows.
		var run_seed_value: Variant = session.world_state.get("run_seed", 0)
		rolled = CrossingFardo.applied(rolled, session, crossing.tuning, started, final, run_seed_value if run_seed_value is int else 0, left_index)
		# el-guardacostas: the crossing that closes the coast meets the cutter (its window clears the rest).
		# la-lancha-de-las-seis: so does the first crossing after a passing boat's radio report, which
		# this launch spends; the final crossing keeps the Strait's own last cutter.
		var cutter_tuning: CutterTuning = CutterTuning.standard()
		var radioed: bool = not final and cutter_tuning.radioed(session.run_record)
		# la-avioneta: a party the American patrol plane reported meets the American cutter in its place.
		var americans: CutterTuning = CutterTuning.of_americans()
		if not final and americans.radioed(session.run_record):
			rolled = CutterPass.applied(rolled, -1, crossing.tuning, americans, true)
		else:
			rolled = CutterPass.applied(rolled, closes_act, crossing.tuning, cutter_tuning, radioed)
		cutter_tuning.spend_radio(session.run_record)
		americans.spend_radio(session.run_record)
		# el-estrecho: the final crossing is the Strait (a last stretch, a squall, sharks, the last cutter).
		# el-canal-68: a run that called the fisherman (the VHF, the buoy's lamp) meets him in the last
		# cutter's place, and his tow takes part of the last stretch.
		rolled = EstrechoPass.applied(rolled, final, crossing.tuning, null, null, EstrechoTuning.standard().met_by(session.run_record))
		# la-jefa-avisa: a tiger that heard the raft leave follows it out once (IslandRoutes.departure_ram).
		# los-delfines-del-musico: a route no shark follows (the dolphins' pod) keeps her off too.
		if started != null and started.shark_multiplier <= 0.0:
			tiger_hit = 0.0
		rolled = TigerPass.applied(rolled, tiger_hit, crossing.tuning)
		# el-fardo: the run met the bale once the plan to be sent still carries it.
		CrossingFardo.mark(rolled, session, crossing.tuning)
	# el-hoyo-azul: the outboard's fuel is spent as the crossing starts, on every peer, so the crossing,
	# its snapshot, its result and the next island's raft have no motor.
	crossing.setup(session, started, peer_ids, starting_integrity, rolled, number, MotorPush.spent(fitted))
	if rolled != null and rolled.boss_beat != null:
		crossing.boss_pass = rolled.index_of(rolled.boss_beat as CrossingBeat)
		crossing.boss_hit = tiger_hit
	if rolled != null:
		# las-rarezas: the GPS's one reading steers the first crossing that could drift.
		crossing.drift.take_fix(crossing.route, session.run_record)
		crossing.stove.seed(crossing, stove_state)
		# Every peer in the run heard the route start just before, so it has this crossing. A peer
		# still joining gets the snapshot once its join is answered (IslandRoutes.send_progress).
		for peer: int in session.multiplayer.get_peers():
			if session.roster.has(peer):
				crossing.share_with(peer)
		for peer: int in crossing._connected_recipients():
			crossing.receive_plan.rpc_id(peer, rolled.to_array(), crossing.integrity.value, crossing.integrity.maximum, crossing.fittings)
	return crossing


## A joiner (crossing-late-join): builds the crossing under way that `snapshot` describes, or
## refreshes it when this peer already has it. Rolls and replays nothing: the plan's beats up to
## the snapshot's time count as fired. Null without a snapshot or its route.
static func restore(session: CoopSession, snapshot: CrossingSnapshot) -> Crossing:
	if snapshot == null:
		return null
	var crossing := session.get_node_or_null(NodePath(node_name_for(snapshot.serial))) as Crossing
	var is_new: bool = crossing == null
	if is_new:
		var started := GameState.content.get_entry(&"routes", snapshot.route_id) as RouteData
		if started == null:
			return null
		crossing = SCENE.instantiate() as Crossing
		crossing.name = node_name_for(snapshot.serial)
		session.add_child(crossing)
		crossing.setup(session, started, snapshot.riders, snapshot.maximum, snapshot.plan, snapshot.serial, snapshot.fittings)
		crossing._fired_to_s = snapshot.elapsed_s + EPSILON_S
	crossing.apply_snapshot(snapshot)
	if is_new:
		# a-bordo-con-nombre: nor does its HUD tell as news what came before.
		(crossing.get_node(^"Hud") as CrossingHud).take_up()
	return crossing


# computadora-humilde: `session`'s crossings, oldest first, without going through all of its children: every
# creature asks this of every player, several times a step.
static func _in(session: Node) -> Array[Crossing]:
	var found: Array[Crossing] = []
	for id: int in _made:
		var crossing := instance_from_id(id) as Crossing
		if crossing != null and crossing.get_parent() == session:
			found.append(crossing)
	return found


## lo-mismo-con-menos: whether a crossing of `session` that is not over has `ground` for its sea. A body asks it several
## times a step.
static func sails_on(session: Node, ground: TerrainQuery) -> bool:
	for id: int in _made:
		var crossing := instance_from_id(id) as Crossing
		if crossing != null and crossing.sea == ground and not crossing.finished and crossing.get_parent() == session:
			return true
	return false


## noche-con-cuatro: whether there is any crossing at all, of whichever session.
static func is_any() -> bool:
	while not _made.is_empty() and not is_instance_id_valid(_made[0]):
		_made.remove_at(0)
	return not _made.is_empty()


## mar-de-luna: the crossing under way in `session` that `peer` rides (not ended, with a plan), or
## null. Every peer can ask: a client's crossing has its plan from the host.
static func ridden_by(session: Node, peer: int) -> Crossing:
	if session == null or peer == 0:
		return null
	for crossing: Crossing in _in(session):
		if not crossing.finished and crossing.plan != null and not crossing.is_queued_for_deletion() and crossing.peers().has(peer):
			return crossing
	return null


## Host: the crossings under way in `session` (not ended, with a plan), oldest first.
static func under_way(session: CoopSession) -> Array[Crossing]:
	var list: Array[Crossing] = []
	for crossing: Crossing in _in(session):
		if not crossing.finished and crossing.plan != null and not crossing.is_queued_for_deletion():
			list.append(crossing)
	return list


## el-norte: the ramp stages the island being left adds to its crossing out: the stages of the norte
## level on the session's sky (NorteTuning.stages_at), 0 with no sky.
static func norte_stages(session: CoopSession, tuning: NorteTuning = null) -> int:
	if session == null or session.sky == null:
		return 0
	var norte: NorteTuning = tuning if tuning != null else NorteTuning.standard()
	return norte.stages_at(session.sky.norte)


## The number the next crossing launched in `session` gets.
static func next_serial(session: CoopSession) -> int:
	return session.get_meta(SESSION_SERIAL_META, 0)


## A joiner: takes the host's next crossing number, so a route started later gets the same node
## name on every peer. The counter never moves down.
static func follow_serial(session: CoopSession, host_next: int) -> void:
	session.set_meta(SESSION_SERIAL_META, maxi(next_serial(session), host_next))


static func node_name_for(number: int) -> String:
	return "Crossing%d" % number


func setup(session: CoopSession, started: RouteData, peer_ids: Array[int], starting_integrity: float, rolled: CrossingPlan, number: int, fitted: Array[StringName] = []) -> void:
	_session = session
	route = started
	plan = rolled
	_peers = peer_ids.duplicate()
	add_to_group(LightKeeper.FIXED_GROUP)
	serial = number
	origin = Vector2(number * ORIGIN_STEP_PX, ORIGIN_Y_PX)
	# Swimmers and board riders share no vessel: the shared one has no integrity, so no deck or lashing.
	var shared: bool = not route.riders_swim and not is_board_route()
	var starting: float = 0.0 if not shared else (starting_integrity if starting_integrity > 0.0 else float(route.vessel_integrity))
	# Only a raft takes fittings (island-stop "Raft maximum and fittings at sea"); they raise its top.
	fittings = []
	if shared and route.vessel == DataEnums.Vessel.RAFT:
		fittings = VesselFittings.checked(fitted, VesselFittings.MAX)
	integrity = VesselIntegrity.create(starting, float(route.vessel_integrity) + VesselFittings.bonus(fittings) if shared else -1.0)
	integrity.broke.connect(_on_broke)
	session.player_rebound.connect(_on_player_rebound)
	sea.default_terrain = DataEnums.Terrain.DEEP
	sea.current = Vector2.ZERO
	if integrity.intact():
		sea.fill_rect(_deck_cells(), DataEnums.Terrain.BEACH)
		_shade_deck()
		_lash = _make_point(RescuePoint.Kind.LASH, 0, tuning.tie_hold_s)
		if route.vessel == DataEnums.Vessel.RAFT:
			_refloat_point = _make_point(RescuePoint.Kind.REFLOAT, 0, tuning.refloat_hold_s)
	if is_board_route():
		for index: int in _peers.size():
			_add_board(_peers[index], index)
	_make_paddles()
	sail.refit(self)
	# golpe-de-mar and pesca-de-arrastre: the hold-on points and the stern line, on every peer; the
	# host (the peer that came with a plan it rolled) also rolls the line's bites.
	swell.setup(self)
	ropes.setup(self)
	troll.setup(self)
	# fogon-a-bordo: a fitted raft's stove and its point, on every peer.
	stove.setup(self)
	if rolled != null and session.multiplayer.is_server():
		troll.roll_bites(self)
	# el-rayo-en-el-palo: the squall's lightning, on every peer.
	lightning = SeaLightning.furnish_sea(self)
	# Drawing only (el-guardacostas): the cutter, its light and its beam.
	add_child(CrossingCutterLook.new())
	# Drawing only (el-bote-del-68): the Miami fisherman's boat and his line, on the Strait.
	add_child(CrossingFishermanLook.new())
	# Drawing only (a-bordo): the companions aboard, seated on the deck or swimming beside it.
	var companions := CrossingCompanionsLook.new()
	companions.name = "Companions"
	add_child(companions)
	for index: int in _peers.size():
		_enter_rider(_peers[index], index)
	# The crossing's own HUD on every peer; it shows only to this crossing's riders.
	var hud := CrossingHud.new()
	hud.name = "Hud"
	add_child(hud)
	# Drawing only (fe-en-la-orilla): the last crossing's lights on the horizon.
	add_child(FalseShoreView.create())
	# Drawing only: a fitted raft's fittings over its deck (island-stop), just above the deck.
	if shared and route.vessel == DataEnums.Vessel.RAFT:
		var fitted_look := RaftFittingsLook.create()
		fitted_look.z_index = -19
		add_child(fitted_look)
	# el-estrecho, la-corriente: the host and a joiner know the plan now; a client when it arrives
	# (receive_plan).
	enter_strait()


## Where a crossing enters its current, once the plan is known. Every peer works it out; nothing is
## sent. Once.
## el-estrecho (crossing "The Strait"): on the final crossing (the session's island keeper says so, as
## it does for the false lights), the vessel rides the Strait's current: its route becomes a copy with
## the Gulf Stream's push. la-farera: with Caridad's lamp lit this run (the host's run flags, mirrored
## to every client and a joiner), the push is eased (EstrechoPass.strait_route) and the beam is drawn
## (FaroBeamView).
## la-corriente (crossing "The Gulf Stream on mid and far crossings"): any other crossing enters the
## Stream (`_enter_stream`).
func enter_strait() -> void:
	if in_strait or in_stream or plan == null or route == null:
		return
	entered = true
	if not fe.is_final(self):
		_enter_stream()
		return
	in_strait = true
	var estrecho := EstrechoTuning.standard()
	var session_now := session()
	lamp_lit = session_now != null and estrecho.lit_by(session_now.run_record)
	route = EstrechoPass.strait_route(route, estrecho, lamp_lit)
	if lamp_lit and get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))) == null:
		add_child(FaroBeamView.create(estrecho))


## la-corriente: a crossing that leaves an island of one of DriftTuning.stream_bands (the band the
## session's island keeper answers by method, as conditions ask it: ConditionCheck.distance_band_of,
## so a crossing never names the keeper's class; none with no keeper) gives its vessel the Stream's
## push when it has less current of its own (CrossingDrift.with_current). Swimmers' routes and routes
## with as much current or more keep their own and are never `in_stream`.
func _enter_stream() -> void:
	var push: float = drift.tuning.stream_push(ConditionCheck.distance_band_of(self))
	var given: RouteData = CrossingDrift.with_current(route, push)
	if given == route:
		return
	route = given
	in_stream = true


func peers() -> Array[int]:
	return _peers


## el-polizon: whether one more can turn up on the vessel: a shared one, afloat, with a place on its deck.
func has_room() -> bool:
	return not finished and integrity.intact() and not is_board_route() and _peers.size() < NetPeers.MAX_PLAYERS


## Every peer (el-polizon): `peer` rides from here on.
func take_on(peer: int) -> void:
	if finished or _peers.has(peer):
		return
	var spot: Vector2 = _clear_spot()
	_peers.append(peer)
	_enter_rider(peer, _peers.size() - 1)
	if body_of(peer) != null and vessel_of(peer).has_integrity() and not is_board_route():
		body_of(peer).global_position = spot
	_dirty = true


## Host: the peers that have this crossing and get its plan, states and result.
func recipients() -> Array[int]:
	return _recipients


## Host: `peer` has this crossing (it heard the route start, or was sent the snapshot) and gets its
## messages from now on.
func share_with(peer: int) -> void:
	if not _recipients.has(peer):
		_recipients.append(peer)


## The session this crossing runs in (its threats spawn through it), or null once it is gone.
func session() -> CoopSession:
	return _session if is_instance_valid(_session) else null


func body_of(peer: int) -> PlayerBody:
	return _session.body(peer) if is_instance_valid(_session) else null


## The peer `player` plays under, or 0 (coop-reconnect: never the node name, which a reclaimed
## body keeps from its first peer).
func peer_of(player: PlayerBody) -> int:
	return _session.peer_of(player) if is_instance_valid(_session) else 0


func rider_state(peer: int) -> Rider:
	return _states.get(peer, Rider.DEAD) as Rider


## True on a route whose riders each ride their own board (vessel-car-board).
func is_board_route() -> bool:
	return route != null and route.vessel == DataEnums.Vessel.BOARD and not route.riders_swim


## The vessel `peer` rides: their own board on a board route, the shared vessel otherwise.
func vessel_of(peer: int) -> VesselIntegrity:
	if is_board_route():
		return boards.get(peer, integrity) as VesselIntegrity
	return integrity


## The deck `peer` stands on: their own board on a board route, the shared deck otherwise.
func deck_rect_of(peer: int) -> Rect2:
	if is_board_route():
		return _board_rect(maxi(_peers.find(peer), 0))
	return deck_rect()


## The centre of the deck, or of the sea when swimmers have no vessel.
func deck_center() -> Vector2:
	return origin + Vector2(SEA_TILES) * TILE_PX * 0.5


func deck_rect() -> Rect2:
	var size := Vector2(DECK_TILES) * TILE_PX
	return Rect2(deck_center() - size * 0.5, size)


func sea_rect() -> Rect2:
	return Rect2(origin, Vector2(SEA_TILES) * TILE_PX)


## lo-que-falta-por-decir: the part of the sea a rider is seen in, which they keep to and what they lost floats in.
func swim_rect() -> Rect2:
	return sea_rect().grow_individual(-EDGE_GAP_PX, -UNDER_HUD_TOP_PX, -EDGE_GAP_PX, -UNDER_HUD_BOTTOM_PX)


## The share of the crossing gone by, 0 to 1 (0 before its plan is here).
func progress() -> float:
	if plan == null or plan.length_s <= 0.0:
		return 0.0
	return clampf(elapsed_s / plan.length_s, 0.0, 1.0)


## How far the sea has scrolled past the vessel, in px, wrapping at two lengths of the 32 px water
## texture (design.md T18). Read-only: the crossing's sea look follows it.
func scroll_px() -> float:
	return _scroll_px


## Host: advances the crossing by `delta` seconds (the body of `_physics_process`).
func advance(delta: float) -> void:
	if finished or plan == null or not multiplayer.is_server():
		return
	# vela-de-lona: a set sail runs the crossing's clock faster (1 with none, furled or in a squall).
	# fe-en-la-orilla: a vessel following the false lights runs it slower.
	elapsed_s += delta * sail.pace(self) * fe.pace(self)
	fe.count(self, delta)
	steer.step(delta, tuning, _active_paddlers(), in_blow() or is_tangled())
	# tarp-sail, gulf-stream: the wind or the current pushes the vessel east (never on the coast).
	# deriva-a-la-vista: a new reason for the drift goes out at once, so every peer's rate is right.
	var drift_was: CrossingDrift.Mode = drift.mode
	drift.step(self, delta)
	if drift.mode != drift_was:
		_dirty = true
	# Leaks drain before this step's beats fire, so a leak opened now drains from the next step.
	_drain_leaks(delta)
	_watch_bow(delta)
	_warn_sharks()
	threats.tick(self, delta)
	# el-guardacostas: the cutter's sweep and chase; a ram ends the crossing caught.
	cutter.step(self, delta)
	if finished:
		return
	swell.step(self)
	ropes.step(self, delta)
	troll.step(self, delta)
	stove.step(self, delta)
	# el-rayo-en-el-palo: before the beats, so the first bolt finds the sail as the blow does.
	if lightning != null:
		lightning.step(delta)
	var reached_s: float = elapsed_s + EPSILON_S
	for item: RefCounted in plan.due(_fired_to_s, reached_s):
		_fire(item as CrossingBeat)
	_fired_to_s = reached_s
	for peer: int in _peers:
		_tick_rider(peer, delta)
	_cut_swimmers()
	_touch_flotsam()
	for encounter: CrossingEncounter in encounters:
		encounter.step(self)
	overboard.step(self)
	_refresh_points()
	var wood: int = _wood_in_water() if can_refloat() else 0
	if wood != wood_shared:
		wood_shared = wood
		_dirty = true
	if elapsed_s >= plan.length_s - EPSILON_S:
		_finish()
		return
	_resync_left_s -= delta
	if _dirty or _resync_left_s <= 0.0:
		_send_state()
	_send_steer(delta)


## The vessel takes a hit; at 0 it breaks (`_on_broke`). Nothing happens without a vessel. On a
## board route the hit takes one board: the next intact one in rider order from the last hit,
## wrapping round (crossing "Board hits"); with none left it hits nothing. A shark hit (`shark`) on a
## route that dumps on a shark attack throws the hit vessel's riders who are aboard and not tied into
## the water (crossing "Shark dumps"). cada-tabla-su-aleta: a pass took its turn as its fin came, so it
## strikes the board it `circled` (`circled_by`), and nothing if that one broke meanwhile. Returns the centre
## of the deck that was hit, where the shark shows (the sea's centre when nothing was).
func hit_vessel(amount: float, shark: bool = false, circled: int = 0) -> Vector2:
	if not is_board_route():
		integrity.hit(ropes.take(self, amount * eased_hit()))
		_dirty = true
		if shark:
			_shark_dump(_peers)
		return deck_center()
	var peer: int = circled if circled != 0 else _next_board()
	if peer == 0:
		return deck_center()
	var hit_at: Vector2 = deck_rect_of(peer).get_center()
	boards[peer].hit(amount)
	_dirty = true
	if shark:
		var riders: Array[int] = [peer]
		_shark_dump(riders)
	return hit_at


## What a rock or a debris that hits takes, as a share of its usual loss: the defensas' factor on
## a fitted raft (island-stop "Defensas at sea"), 1 otherwise. Squalls and sharks never use it.
## los-recuerdos: times the vessel factor of the keepsakes its living riders carry (the knot: x0.75).
func hazard_factor() -> float:
	return VesselFittings.factor(fittings, ModifierData.Stat.VESSEL_HAZARD_DAMAGE) * Recuerdos.riders_factor(_living_bodies(), ModifierData.Stat.VESSEL_HAZARD_DAMAGE)


## la-mano-del-mar: what any hit takes off the shared raft at the run's Experiencia level, as a share of
## the usual (1 at level 0). Leaks and boards are as ever.
func eased_hit() -> float:
	return Experiencia.raft_hit_factor(Experiencia.run_level())


## los-recuerdos-hablan: a rock or debris hit the party's raft and it is still in one piece: whoever's keepsake
## took some of the hit hears so.
func tell_hazard_held() -> void:
	if not is_board_route() and integrity.intact():
		Recuerdos.tell_riders(_living_bodies(), ModifierData.Stat.VESSEL_HAZARD_DAMAGE)


## las-rarezas: what the gear of a living rider aboard makes of a leak or a squall's hit, as a share of
## the usual (the hand pump); two pumps bail no better than one, and nobody aboard bails nothing.
func bail_factor(stat: ModifierData.Stat) -> float:
	var best: float = 1.0
	for body: PlayerBody in CrossingDrift.riders_aboard(self):
		best = minf(best, Equipo.vessel_factor(body, stat))
	return best


func _living_bodies() -> Array:
	var riders: Array = []
	for peer: int in _peers:
		riders.append(body_of(peer))
	return riders


## Whether the raft's deck is shade for riders aboard: it has a toldo (island-stop "Toldo at sea").
func deck_shaded() -> bool:
	return integrity.intact() and VesselFittings.has_flag(fittings, ModifierData.Stat.VESSEL_DECK_SHADE)


## Every vessel takes the hit at once (a squall): the shared one, or every intact board.
func hit_every_vessel(amount: float) -> void:
	integrity.hit(amount * eased_hit() if is_board_route() else ropes.take(self, amount * eased_hit()))
	for peer: int in boards:
		boards[peer].hit(amount)
	_dirty = true


## Host: something the clients hold changed (the sail): the state goes out on the next step.
func touch() -> void:
	_dirty = true


## Host: `peer` stops paddling (they let go of the paddle).
func stop_paddling(peer: int) -> void:
	if steer.paddlers.has(peer):
		_dirty = true
	steer.stop(peer)


## True during a squall's blow: the squall's hit and the seconds after it (crossing "Squall line on
## the crossing").
func in_blow() -> bool:
	if plan == null:
		return false
	var hit: float = plan.squall_hit_s()
	return hit >= 0.0 and elapsed_s >= hit - EPSILON_S and elapsed_s < hit + tuning.squall_blow_s


## coop-hands "Vigía": where `peer`'s bow spot is: the middle of their deck's north edge (the shared
## deck's, or their own board's nose), a quarter tile in.
func bow_spot(peer: int) -> Vector2:
	var rect: Rect2 = deck_rect_of(peer)
	return Vector2(rect.get_center().x, rect.position.y + TILE_PX * 0.25)


## Every bow spot with a deck under it now: the shared deck's, or each intact board's.
func bow_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	if is_board_route():
		for peer: int in _peers:
			if boards.has(peer) and boards[peer].intact():
				spots.append(bow_spot(peer))
	elif integrity.intact():
		spots.append(bow_spot(0))
	return spots


## el-sargazo: what a mat holds, and what the riders say while one floats ahead, in as many ways (LineWays:
## pairs, flattened).
const SARGASSUM_FISH: StringName = &"fish_raw"
const SARGASSUM_LINE: PackedStringArray = [
	"Sargazo. Si nos agarra hay que remar el doble... pero debajo hay pescao.", "Sargassum! If it grabs us we paddle twice as hard... but it hides fish.",
	"Sargazo al frente: aquí nadie ha chapeao. Si nos agarra se rema el doble, pero debajo hay pescao.", "Sargassum ahead: nobody's mowed the sea. If it grabs us it's double the paddling, but there's fish under it.",
	"El mar no se ha peinao: sargazo. Si nos enreda se rema el doble, pero debajo hay pescao.", "The sea hasn't combed its hair: sargassum. If it tangles us it's double the paddling, but there's fish under it.",
	"Sargazo: ahí 'tá la ensalada. Si nos agarra se rema el doble, pero debajo viene el pescao.", "Sargassum: there's the salad. If it grabs us it's double the paddling, but the fish is right underneath.",
	"Sargazo, pegajoso como tía en cumpleaños. Si nos agarra se rema el doble, pero debajo hay pescao.", "Sargassum, clingy as an aunt at a birthday. If it grabs us it's double the paddling, but there's fish under it.",
]


## la-tromba: what the riders say while a waterspout comes, by the side it bears down on.
const WATERSPOUT_EAST: PackedStringArray = ["¡Una tromba por la derecha! ¡Vete pa' la izquierda y rema!", "A waterspout on the right! Go to the left side and paddle!"]
const WATERSPOUT_WEST: PackedStringArray = ["¡Una tromba por la izquierda! ¡Vete pa' la derecha y rema!", "A waterspout on the left! Go to the right side and paddle!"]


## Seconds earlier than usual a beat is warned now: the vigía's lead while a rider is on watch.
func early_lead_s() -> float:
	return tuning.vigia_lead_s if lookout != 0 else 0.0


## Whether beat `index` was warned early, by a lookout or by the raft's lamp.
func warned_early(index: int) -> bool:
	return early.has(index)


## Seconds before its usual warning that rock or debris `index` was called: the vigía's lead, or the
## lamp's with nobody on watch; 0 when it was not.
func called_lead_s(index: int) -> float:
	if not early.has(index):
		return 0.0
	return tuning.lamp_lead_s if lookout == 0 and farol_lit() else tuning.vigia_lead_s


## lo-que-dice-la-mar: whether the raft's lamp burns now: fitted, on a raft that floats, in the phases
## every light is lit in. Every peer reads it alike.
func farol_lit() -> bool:
	if finished or not integrity.intact() or not fittings.has(LightTuning.standard().raft_fitting_id):
		return false
	var keeper := LightKeeper.of(_session)
	return keeper != null and keeper.lit_now()


## The raft's lamp as a fixed light (LightKeeper.FIXED_GROUP): its light on the deck while it burns.
func light_kind_now() -> LightKind:
	return LightTuning.standard().raft_kind if farol_lit() else null


func light_point() -> Vector2:
	return to_global(deck_center())


## The rocks and debris a lookout or the lamp has called that are still beyond the sea's north edge.
func early_beats() -> Array[CrossingBeat]:
	var list: Array[CrossingBeat] = []
	if plan == null:
		return list
	for index: int in early:
		var beat := plan.beat_at(index)
		if beat != null and beat.is_lane_beat() and elapsed_s < beat.time_s - tuning.hazard_lead_s - EPSILON_S:
			list.append(beat)
	return list


## coop-hands "Achicador": whether `peer` plugged a leak within the window, so their next plug is quick.
func is_bailing(peer: int) -> bool:
	return bailers.get(peer, -1.0) > elapsed_s + EPSILON_S


## Seconds `peer` holds to plug a leak now.
func plug_hold_s_for(peer: int) -> float:
	return tuning.plug_hold_s * (tuning.achique_hold_factor if is_bailing(peer) else 1.0)


## How fast a lane beat comes down the sea, in px/s: from the sea's north edge to the deck's middle
## in the hazard lead time.
func beat_speed_px() -> float:
	return TILE_PX * SEA_TILES.y * 0.5 / tuning.hazard_lead_s


## Where a lane beat is now (session coordinates): its lane beside the vessel's lateral position,
## and its time to come measured up the sea from the deck's middle.
func beat_center(beat: CrossingBeat) -> Vector2:
	var x: float = deck_center().x + (beat.lane - steer.position) * TILE_PX
	var y: float = deck_center().y - (beat.time_s - elapsed_s) * beat_speed_px()
	return Vector2(x, y)


## The width in tiles of a lane beat: a rock, debris, or a flotsam piece (one tile).
func beat_width_tiles(beat: CrossingBeat) -> float:
	match beat.kind:
		CrossingBeat.Kind.ROCK:
			return tuning.waterspout_width_tiles if beat.is_waterspout() else tuning.rock_width_tiles
		CrossingBeat.Kind.DEBRIS:
			return tuning.sargassum_width_tiles if beat.is_sargassum() else tuning.debris_width_tiles
	return 1.0


## el-sargazo: whether a sargassum mat clings to the vessel now (host; paddling is halved).
func is_tangled() -> bool:
	return elapsed_s < tangled_until_s - EPSILON_S


## el-sargazo, host: a sargassum mat caught the vessel (`beat_hits_vessel`): paddling is halved for
## `sargassum_hold_s`, and the first rider aboard with room pulls `sargassum_fish` raw fish from it;
## what does not fit in their bag floats beside the deck (all of it, by the first of them, when nobody
## has room: lo-que-dice-la-mar).
func tangle_in(beat: CrossingBeat) -> void:
	tangled_until_s = maxf(tangled_until_s, elapsed_s + tuning.sargassum_hold_s)
	var hands: PlayerBody = null
	var got: int = 0
	for peer: int in _peers:
		var body := body_of(peer) if rider_state(peer) == Rider.ABOARD else null
		if body == null or body.meters.dead:
			continue
		got = body.inventory.add(SARGASSUM_FISH, tuning.sargassum_fish)
		if got > 0 or hands == null:
			hands = body
		if got > 0:
			break
	if hands != null:
		fished += 1
		if got > 0:
			SeaTakes.show(self, hands, SARGASSUM_FISH, SeaTakes.weed_at(self, beat, peer_of(hands)))
		if got < tuning.sargassum_fish:
			hands.inventory.overflowed.emit(SARGASSUM_FISH, tuning.sargassum_fish - got, -1, -1.0)
	_dirty = true


## lo-que-dice-la-mar, host: what had no room in the bag of `body`, a rider of this crossing, floats
## beside their deck (CrossingOverboard.lay). The player asks it by name when their bag overflows at sea.
## False when they do not ride here or there is no deck.
func lay_afloat(body: PlayerBody, item_id: StringName, count: int, uses: int, spoil_left_s: float) -> bool:
	if finished or not _peers.has(peer_of(body)):
		return false
	return not overboard.lay(self, peer_of(body), item_id, count, uses, spoil_left_s).is_empty()


## bota-algo: whether `body` rides aboard a deck of this crossing that still floats. The player asks it by name.
func has_on_deck(body: PlayerBody) -> bool:
	var peer: int = peer_of(body)
	return not finished and _peers.has(peer) and rider_state(peer) == Rider.ABOARD and vessel_of(peer).intact()


## bota-algo, host: `stack`, just taken out of the bag of `body`, goes over the side of their deck and floats there
## as what they had no room for does.
func throw_over(body: PlayerBody, stack: InventorySlot) -> void:
	overboard.throw_over(self, peer_of(body), stack)


## el-sargazo: the riders' line while a mat floats on the sea ahead (it is drawn already); empty with
## none.
func sargassum_line(locale: String) -> String:
	if plan == null:
		return ""
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.is_sargassum() and elapsed_s >= beat.time_s - tuning.hazard_lead_s - EPSILON_S and elapsed_s < beat.time_s + tuning.sargassum_hold_s - EPSILON_S:
			return words.line(session(), "sargazo", SARGASSUM_LINE, locale)
	return ""


## la-tromba: the integrity a rock beat takes when it hits: a waterspout's or a rock's.
func rock_hit_for(beat: CrossingBeat) -> float:
	return tuning.waterspout_hit if beat != null and beat.is_waterspout() else tuning.rock_hit


## la-tromba: the waterspout called now (within `waterspout_warn_s` of its time, not yet passed), or
## null.
func waterspout_coming() -> CrossingBeat:
	if plan == null:
		return null
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.is_waterspout() and elapsed_s >= beat.time_s - tuning.waterspout_warn_s - EPSILON_S and elapsed_s < beat.time_s - EPSILON_S:
			return beat
	return null


## la-tromba: the riders' line while a waterspout is coming: which side it bears down on, so they
## paddle the other way (CrossingSteer.EAST or WEST; 0: the one it asks for now); empty with none.
func waterspout_line(locale: String, way: int = 0) -> String:
	var beat := waterspout_coming()
	if beat == null:
		return ""
	var go: int = way if way != 0 else CrossingCourse.spout_way(self, beat)
	return Habla.of_pair(WATERSPOUT_WEST if go == CrossingSteer.EAST else WATERSPOUT_EAST, locale)


## Whether a lane beat is still to be drawn: every rock and debris, and each flotsam piece nobody
## has taken (la-balsa-de-al-lao: another raft, hailed, rows on).
func beat_shown(beat: CrossingBeat) -> bool:
	if beat.kind == CrossingBeat.Kind.FLOTSAM and plan != null:
		var met := encounter_of(tuning.flotsam_piece(beat.extra))
		if met != null and met.tuning.hailed:
			return true
		return not taken.has(plan.index_of(beat))
	return beat.is_lane_beat()


## True while a lane beat is anywhere on the sea.
func beat_on_sea(beat: CrossingBeat) -> bool:
	var rect := sea_rect().grow(TILE_PX)
	return beat.is_lane_beat() and rect.has_point(beat_center(beat))


## The vessel's half width in tiles and its centre's offset east of the deck's centre in tiles: the
## shared deck, or the whole row of boards. Zero width with no vessel.
func vessel_span_tiles() -> Vector2:
	if is_board_route():
		var first := _board_rect(0)
		var last := _board_rect(maxi(_peers.size() - 1, 0))
		var centre_px: float = (first.position.x + last.end.x) * 0.5
		return Vector2((last.end.x - first.position.x) * 0.5 / TILE_PX, (centre_px - deck_center().x) / TILE_PX)
	if integrity.has_integrity():
		return Vector2(tuning.vessel_width_tiles * 0.5, 0.0)
	return Vector2.ZERO


## Host: whether the rock or debris `beat` hits the vessel at its time: its lane closer to the
## vessel's lateral position than their two half widths (crossing "Scrolling hazards"). False with
## no vessel left to hit.
func beat_hits_vessel(beat: CrossingBeat) -> bool:
	var span: Vector2 = vessel_span_tiles()
	if span.x <= 0.0:
		return false
	if is_board_route():
		var any_intact: bool = false
		for peer: int in boards:
			any_intact = any_intact or boards[peer].intact()
		if not any_intact:
			return false
	elif not integrity.intact():
		return false
	var centre: float = steer.position + span.y
	return absf(beat.lane - centre) < span.x + beat_width_tiles(beat) * 0.5 - EPSILON_S


## Host: debris that hit the vessel (`beat_hits_vessel`): it takes the debris hit and, still afloat,
## a leak on the half of its deck nearer the debris (crossing "Leaks"). On a board route the next
## intact board in turn takes both. Nothing happens with no vessel left.
func hole_vessel(beat: CrossingBeat) -> void:
	var vessel_peer: int = 0
	var vessel: VesselIntegrity = integrity
	if is_board_route():
		vessel_peer = _next_board()
		if vessel_peer == 0:
			return
		vessel = boards[vessel_peer]
	elif not integrity.intact():
		return
	var east: bool = beat.lane > steer.position + vessel_span_tiles().y + EPSILON_S
	if vessel == integrity:
		# lo-que-dice-la-regla: tight ropes take their share of this hit as of any other (crossing "The raft's ropes").
		vessel.hit(ropes.take(self, tuning.debris_hit * hazard_factor() * eased_hit()))
	else:
		vessel.hit(tuning.debris_hit)
	tell_hazard_held()
	if vessel.intact():
		leaks.open(vessel_peer, east, tuning.max_leaks)
	_dirty = true
	_sync_plug_points()


## Where leak `leak` is (session coordinates): its spot on the deck or board it holes.
func leak_position(leak: Dictionary) -> Vector2:
	var vessel_peer: int = leak.get("vessel", 0)
	var centre: Vector2 = deck_rect_of(vessel_peer).get_center() if vessel_peer != 0 else deck_center()
	return centre + Vector2(float(leak.get("x", 0.0)), float(leak.get("y", 0.0))) * TILE_PX


## Host: `peer` takes the flotsam piece of beat `index` (crossing "Flotsam"): an item into their
## inventory, a plank lashed onto their vessel. False, and the piece still floating, when it was
## taken, the inventory has no room, or a plank has no vessel to go on.
func take_flotsam(index: int, peer: int) -> bool:
	var beat := plan.beat_at(index) if plan != null else null
	var body := body_of(peer)
	if beat == null or beat.kind != CrossingBeat.Kind.FLOTSAM or taken.has(index) or body == null:
		return false
	var piece: StringName = tuning.flotsam_piece(beat.extra)
	if piece == BottleTuning.PIECE_ID:
		# botella-al-mar: the bottle is no item: it is read, and the run's keeper owes a wreck.
		bottle.fished(self, peer)
		SeaTakes.show_from_piece(self, body, BottleTuning.standard().icon_item, index)
	elif encounter_of(piece) != null:
		# crossing-encounters: a castaway or a turtle is no item: it is helped.
		if not encounter_of(piece).take(self, peer):
			return false
	elif piece == fardo.tuning.item_id:
		# el-fardo: the bale goes into the bag with the run flag its owners come for.
		if not fardo.take(self, peer):
			return false
	elif piece == CrossingTuning.PLANK_ID:
		var vessel := vessel_of(peer)
		if not vessel.intact():
			return false
		vessel.repair(tuning.plank_repair)
	elif body.inventory.add(piece, 1) < 1:
		return false
	else:
		SeaTakes.show_from_piece(self, body, piece, index)
	taken[index] = peer
	_dirty = true
	return true


## crossing-encounters: the encounter whose flotsam piece is `piece`, or null.
func encounter_of(piece: StringName) -> CrossingEncounter:
	for encounter: CrossingEncounter in encounters:
		if encounter.tuning.piece_id == piece:
			return encounter
	return null


## nadie-va-solo, every peer: whoever rides this crossing and is no player, in the order they take their seats: the
## companions aboard with its riders, as this peer's keeper has them, then who was pulled out of the water
## (EncounterTuning.rides_as). Nobody once it has ended. The keeper is found by its group, never by its class (the import
## loads in a cycle).
func passengers() -> Array[StringName]:
	var found: Array[StringName] = []
	if finished or not is_inside_tree():
		return found
	for node: Node in get_tree().get_nodes_in_group(CrossingCompanionsLook.KEEPERS_GROUP):
		if node.multiplayer == multiplayer and not node.is_queued_for_deletion() and node.has_method(&"aboard_with"):
			found.assign(node.call(&"aboard_with", peers()))
			break
	for encounter: CrossingEncounter in encounters:
		if encounter.state > 0 and not encounter.tuning.rides_as.is_empty():
			found.append(encounter.tuning.rides_as)
	return found


## la-ultima-lectura: the call of whoever is out there, the first encounter's that is due in `locale`, or "".
## a-su-hora: `in_trouble`, only of somebody who needs help.
func sight_call(locale: String, in_trouble: bool = false) -> String:
	for encounter: CrossingEncounter in encounters:
		if in_trouble and not encounter.tuning.needs_help:
			continue
		var line: String = encounter.sight_for(self, locale)
		if not line.is_empty():
			return line
	return ""


## Every encounter's line now in `locale`, the first that has one, or "". la-tropa-entera: with `only_endings`, for
## whoever is down, only how one ended.
func encounter_line(locale: String, only_endings: bool = false) -> String:
	for encounter: CrossingEncounter in encounters:
		if only_endings and encounter.state == 0:
			continue
		var line: String = encounter.line_for(self, locale)
		if not line.is_empty():
			return line
	return ""


## Whether the shark pass `beat` was shooed before its strike.
func is_shooed(beat: CrossingBeat) -> bool:
	return plan != null and shooed.has(plan.index_of(beat))


## la-jefa-avisa: whether beat `index` is the tiger's pass.
func is_boss_pass(index: int) -> bool:
	return boss_pass >= 0 and index == boss_pass


## Host: what an unshooed shark pass `beat` takes from the vessel: the tiger's vessel damage for her
## pass (la-jefa-avisa), a reef shark's otherwise.
func shark_hit_for(beat: CrossingBeat) -> float:
	if plan != null and boss_hit > 0.0 and is_boss_pass(plan.index_of(beat)):
		return boss_hit
	return tuning.shark_hit


# Clients and joiners: the host's tiger pass, when it names a shark pass of the plan.
func _read_boss(value: Variant) -> void:
	if not value is int or plan == null:
		return
	var index: int = value
	var beat := plan.beat_at(index)
	if index == -1 or (beat != null and beat.kind == CrossingBeat.Kind.SHARK_PASS):
		boss_pass = index


## Host: the shark pass of beat `index` is shooed off, when a rider's hold completes before its
## strike: it leaves and bites and hits nothing. False once it struck, or for anything else.
func shoo_shark(index: int) -> bool:
	var beat := plan.beat_at(index) if plan != null else null
	if beat == null or beat.kind != CrossingBeat.Kind.SHARK_PASS or shooed.has(index) or not fins.has(index):
		return false
	if elapsed_s >= beat.time_s - EPSILON_S:
		return false
	shooed[index] = true
	threats.shooed(beat, self)
	_dirty = true
	_sync_shoo_points()
	return true


## Host: where the shark pass `beat`'s fin circles: 1 tile off the side it names, beside the shared
## deck, beside the board next in turn (which is that board's turn), or beside the swimmers with no vessel.
func fin_spot(beat: CrossingBeat) -> Vector2:
	var east: bool = beat.side() == CrossingBeat.Side.EAST
	var rect: Rect2 = deck_rect()
	if is_board_route():
		var peer: int = _next_board()
		rect = deck_rect_of(peer) if peer != 0 else _board_rect(0)
	elif not integrity.has_integrity():
		var middle := Vector2.ZERO
		var count: int = 0
		for peer: int in _peers:
			var body := body_of(peer)
			if body != null and rider_state(peer) == Rider.IN_WATER:
				middle += body.global_position
				count += 1
		var centre: Vector2 = middle / count if count > 0 else deck_center()
		rect = Rect2(centre - Vector2(TILE_PX, TILE_PX) * 0.5, Vector2(TILE_PX, TILE_PX))
	return _beside(rect, east)


## cada-tabla-su-aleta: whether the fin of beat `index` circles what `peer` rides: always off a board route; on one,
## the board it was warned beside. Boards never move, so every peer reads the same.
func fin_is_at(index: int, peer: int) -> bool:
	if not is_board_route():
		return true
	var beat := plan.beat_at(index) if plan != null else null
	return beat != null and fins.has(index) and (fins[index] as Vector2).is_equal_approx(_beside(deck_rect_of(peer), beat.side() == CrossingBeat.Side.EAST))


## cada-tabla-su-aleta, host: whose board the fin of `beat` circles; 0 off a board route, or for a pass never warned.
func circled_by(beat: CrossingBeat) -> int:
	if not is_board_route():
		return 0
	for peer: int in _peers:
		if fin_is_at(plan.index_of(beat), peer):
			return peer
	return 0


## Host: where the shark of `beat` strikes a vessel it hit, whose deck (or board) is centred at
## `hit_center`: 1 tile off that deck's edge on the side the pass names, level with its middle, so
## the shark is never on the planks (owner, art waves QS1 (a), 2026-11-16).
func strike_spot(beat: CrossingBeat, hit_center: Vector2) -> Vector2:
	var size := Vector2(BOARD_TILES if is_board_route() else DECK_TILES) * TILE_PX
	return _beside(Rect2(hit_center - size * 0.5, size), beat.side() == CrossingBeat.Side.EAST)


# 1 tile off `rect`'s east or west edge, level with its middle.
func _beside(rect: Rect2, east: bool) -> Vector2:
	var x: float = rect.end.x + TILE_PX if east else rect.position.x - TILE_PX
	return Vector2(x, rect.get_center().y)


## The prompt's name for the flotsam piece of beat `index` in `locale`: the item's name, or "" for a
## plank (the prompt's own label names it).
func flotsam_name(index: int, locale: String) -> String:
	var beat := plan.beat_at(index) if plan != null else null
	if beat == null:
		return ""
	var piece: StringName = tuning.flotsam_piece(beat.extra)
	if piece == BottleTuning.PIECE_ID:
		return CrossingText.pick(bottle.tuning.piece_name, locale)
	if encounter_of(piece) != null:
		return CrossingText.pick(encounter_of(piece).tuning.piece_name, locale)
	var item := GameState.content.get_entry(&"items", piece) as ItemData
	return item.get_display_name(locale) if item != null else ""


## bota-algo: the item the flotsam piece of beat `index` puts in a bag, or &"" for one that goes in none (a plank, a
## bottle, somebody to help).
func flotsam_item(index: int) -> StringName:
	var beat := plan.beat_at(index) if plan != null else null
	var piece: StringName = tuning.flotsam_piece(beat.extra) if beat != null else &""
	return piece if encounter_of(piece) == null and GameState.content.get_entry(&"items", piece) != null else &""


## la-balsa-de-al-lao: the grab prompt's id for the piece of beat `index`: its encounter's own, or the
## grab's.
func flotsam_prompt(index: int) -> StringName:
	var beat := plan.beat_at(index) if plan != null else null
	var met := encounter_of(tuning.flotsam_piece(beat.extra)) if beat != null else null
	return met.tuning.prompt_id if met != null and not met.tuning.prompt_id.is_empty() else &"grab"


## A shark's bite on a swimmer: health and bleeding. `by` is the biting creature's id, the cause
## of death if it kills.
func bite_swimmer(peer: int, by: StringName = CreatureThreats.SHARK_ID) -> void:
	var body := body_of(peer)
	if body == null:
		return
	body.meters.harm(tuning.shark_swimmer_damage, by)
	Fechorias.tally(body, Fechorias.Deed.BITTEN)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)


## A rider aboard goes into the water for 10 energy. por-donde-viene-la-ola: thrown `way` (1 east, -1 west), over that
## side of their vessel if it still floats; 0: over the nearest edge (`_swim`).
func throw_in(peer: int, way: float = 0.0) -> void:
	var state: Rider = rider_state(peer)
	var body := body_of(peer)
	if body == null or (state != Rider.ABOARD and state != Rider.TIED):
		return
	_set_state(peer, Rider.IN_WATER)
	if way != 0.0 and vessel_of(peer).intact():
		body.global_position = _over_side(peer, body.global_position, way)
	# la-practica: each level of Navegación divides what the fall costs.
	body.meters.spend_energy(tuning.fall_in_energy / Practica.sea_factor(body))
	# lo-que-se-lleva-el-mar: what they held goes into the water with them.
	overboard.fell_in(self, peer)
	Fechorias.tally(body, Fechorias.Deed.FELL_IN)


# por-donde-viene-la-ola: where a rider at `from` comes up when thrown over the `way` side of their vessel: level with
# where they stood, or as near to it along that side as leaves room for whoever swims there already.
func _over_side(peer: int, from: Vector2, way: float) -> Vector2:
	var deck: Rect2 = deck_rect_of(peer)
	var at := Vector2(deck.end.x + EDGE_GAP_PX if way > 0.0 else deck.position.x - EDGE_GAP_PX, from.y)
	for step: int in _peers.size() * 2 + 1:
		var beside: float = ceilf(step / 2.0) * SWIM_APART_PX * (1.0 if step % 2 == 1 else -1.0)
		var spot: Vector2 = at + Vector2(0.0, beside)
		if spot.y < deck.position.y - SWIM_APART_PX or spot.y > deck.end.y + SWIM_APART_PX:
			continue
		if not _peers.any(func(other: int) -> bool: return other != peer and _swims_near(other, spot)):
			return spot
	return at


func _swims_near(peer: int, spot: Vector2) -> bool:
	var body := body_of(peer)
	return body != null and rider_state(peer) == Rider.IN_WATER and body.global_position.distance_to(spot) < SWIM_APART_PX - 1.0


func tie(peer: int) -> void:
	if rider_state(peer) == Rider.ABOARD and integrity.intact():
		_set_state(peer, Rider.TIED)


func untie(peer: int) -> void:
	if rider_state(peer) == Rider.TIED:
		_set_state(peer, Rider.ABOARD)


## A swimmer climbs or is pulled onto their own deck: the shared one, or their own board. Nothing
## happens without that vessel intact.
func bring_aboard(peer: int) -> void:
	var body := body_of(peer)
	if body == null or rider_state(peer) != Rider.IN_WATER or not vessel_of(peer).intact():
		return
	body.global_position = _clear_spot() if _peers.size() > 1 and not is_board_route() else _spot(_peers.find(peer))
	_set_state(peer, Rider.ABOARD)


## por-donde-viene-la-ola: whether `peer`, in the water by the last word this peer has of their state, is back on their
## vessel already: the host puts them there and changes their state in one step, and tells of the two in
## different messages. It asks where the host has them and not where this peer draws them, ahead of it or behind: the
## host keeps every swimmer off a deck that floats (`_tick_rider`), and whoever is aboard inside its edge. Whoever has
## not been seen off the deck since their state said water is on the way over the side, not back. Asked every
## frame, so it knows who has been out.
func has_come_aboard(peer: int) -> bool:
	var body := body_of(peer)
	if body == null or rider_state(peer) != Rider.IN_WATER or not vessel_of(peer).intact():
		_been_out.erase(peer)
		return false
	if deck_rect_of(peer).grow(-DeckEdge.INSIDE_PX * 0.5).has_point(_place_of(body)):
		return _been_out.has(peer)
	_been_out[peer] = true
	return false


# Where the host has `body`: here, or as it last told this peer.
func _place_of(body: PlayerBody) -> Vector2:
	if not is_inside_tree() or multiplayer.is_server():
		return body.global_position
	return body.global_position - body.position + body.net.net_position


## Clients: the plan, the vessel's starting integrity and, for a fitted raft, its maximum and
## fittings (island-stop), rolled or read by the host.
@rpc("authority", "call_remote", "reliable")
func receive_plan(plan_data: Array, vessel_value: float, vessel_max: float = 0.0, vessel_fittings: Array = []) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or plan != null or not is_finite(vessel_value) or not is_finite(vessel_max):
		return
	var received := CrossingPlan.from_array(plan_data)
	if received == null:
		return
	plan = received
	enter_strait()
	if integrity.has_integrity():
		if route.vessel == DataEnums.Vessel.RAFT and not is_board_route():
			fittings = VesselFittings.checked(vessel_fittings, VesselFittings.MAX)
			var top: float = float(route.vessel_integrity) + VesselFittings.bonus(fittings)
			integrity.maximum = maxf(integrity.maximum, minf(vessel_max, top))
			_shade_deck()
			sail.refit(self)
			# fogon-a-bordo: a client's stove comes with the fittings.
			stove.setup(self)
		integrity.value = clampf(vessel_value, 0.0, integrity.maximum)


## Clients: every rider's state, the vessel's integrity and every board's (peer -> value, a board
## route only), on change and every second.
@rpc("authority", "call_remote", "reliable")
func receive_state(states: Dictionary, vessel_value: float, time_s: float, board_values: Dictionary = {}, play: Dictionary = {}) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or finished or not is_finite(vessel_value) or not is_finite(time_s):
		return
	_apply_state(states, vessel_value, time_s, board_values)
	apply_play(play)


## Clients: the vessel's lateral position and velocity as the host has it now, sent while it changes.
@rpc("authority", "call_remote", "unreliable_ordered")
func receive_steer(steer_data: Array, time_s: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or finished or not is_finite(time_s):
		return
	steer.read(steer_data, tuning)


## What the crossing's play state is now (crossing "Crossing play state on every peer"), as plain
## values: the lateral position.
func play_state() -> Dictionary:
	var taken_map: Dictionary = {}
	taken_map.merge(taken)
	var fin_map: Dictionary = {}
	fin_map.merge(fins)
	var shooed_list: Array = []
	shooed_list.append_array(shooed.keys())
	var bailer_map: Dictionary = {}
	bailer_map.merge(bailers)
	var paddler_map: Dictionary = {}
	paddler_map.merge(steer.paddlers)
	var crew: Dictionary = {"lookout": lookout, "early": early.keys(), "bailers": bailer_map, "paddlers": paddler_map}
	var play: Dictionary = {"steer": steer.to_array(), "leaks": leaks.to_array(), "taken": taken_map, "fins": fin_map, "shooed": shooed_list, "crew": crew, "sail": sail.code()}
	# The four crossing changes of 2026-12-10: floating things, swells, the stern line (and the shark
	# passes its blood added to the plan) and the bottle.
	play["adrift"] = overboard.to_array()
	play["swell"] = swell.to_array()
	play["ropes"] = ropes.to_array()
	play["troll"] = troll.to_array()
	play["late"] = plan.late_array() if plan != null else []
	play["bottle"] = bottle.to_array()
	play["fardo"] = fardo.to_array()
	play["encounters"] = encounters.map(func(encounter: CrossingEncounter) -> Array: return encounter.to_array())
	play["drift"] = drift.offset_tiles
	play["drift_mode"] = int(drift.mode)
	play["stove"] = stove.to_array()
	play["cutter"] = cutter.to_array()
	play["boss"] = boss_pass
	play["cling"] = _clinging.keys()
	play["wood"] = wood_shared
	return play


## Clients and joiners: the host's play state; malformed parts are ignored.
func apply_play(play: Dictionary) -> void:
	# pesca-de-arrastre: the passes blood added come first, so the fins and shooed passes that name
	# them by index are in range below.
	if plan != null and play.has("late"):
		plan.read_late(play["late"], troll.tuning.most_blood_sharks())
	overboard.read(play.get("adrift"), self)
	swell.read(play.get("swell"), self)
	ropes.read(play.get("ropes"), self)
	troll.read(play.get("troll"), self)
	bottle.read(play.get("bottle"), self)
	fardo.read(play.get("fardo"), self)
	var met: Variant = play.get("encounters")
	if met is Array:
		for index: int in mini((met as Array).size(), encounters.size()):
			encounters[index].read((met as Array)[index], self)
	stove.read(play.get("stove"), self)
	cutter.read(play.get("cutter"))
	_read_boss(play.get("boss"))
	_read_clinging(play.get("cling"))
	if play.get("wood") is int:
		wood_shared = maxi(play["wood"], 0)
	if play.has("steer"):
		steer.read(play["steer"], tuning)
	if play.has("leaks") and leaks.read(play["leaks"], tuning.max_leaks * (NetPeers.MAX_PLAYERS + 1)):
		_sync_plug_points()
	if play.get("taken") is Dictionary:
		var events: int = plan.events.size() if plan != null else 0
		for index: Variant in play["taken"]:
			var peer: Variant = play["taken"][index]
			if index is int and peer is int and index >= 0 and index < events:
				taken[index] = peer
	var shark_changed: bool = false
	if play.get("fins") is Dictionary:
		var count: int = plan.events.size() if plan != null else 0
		for index: Variant in play["fins"]:
			var spot: Variant = play["fins"][index]
			if index is int and spot is Vector2 and (spot as Vector2).is_finite() and index >= 0 and index < count and not fins.has(index):
				fins[index] = spot
				shark_changed = true
	if play.get("shooed") is Array:
		for index: Variant in play["shooed"]:
			if index is int and not shooed.has(index):
				shooed[index] = true
				shark_changed = true
	if shark_changed:
		_sync_shoo_points()
	if play.get("crew") is Dictionary:
		_apply_crew(play["crew"])
	sail.read(play.get("sail"), self)
	drift.read_mode(play.get("drift_mode"), self)
	drift.read(play.get("drift"), self)


# Clients: the host's stations (coop-hands "Raft stations"): the lookout (a rider, or 0), the beats
# warned early (they only add up), the achicadores' windows and who paddles on which side (drawing only).
# Malformed parts are ignored.
func _apply_crew(crew: Dictionary) -> void:
	var watch: Variant = crew.get("lookout")
	if watch is int and (watch == 0 or _peers.has(watch)):
		lookout = watch
	var count: int = plan.events.size() if plan != null else 0
	if crew.get("early") is Array:
		for index: Variant in crew["early"]:
			if index is int and index >= 0 and index < count:
				early[index] = true
	if crew.get("bailers") is Dictionary:
		var windows: Dictionary[int, float] = {}
		for peer: Variant in crew["bailers"]:
			var until: Variant = crew["bailers"][peer]
			if peer is int and _peers.has(peer) and (until is float or until is int) and is_finite(float(until)):
				windows[peer] = float(until)
		bailers = windows
	if crew.get("paddlers") is Dictionary:
		var paddling: Dictionary[int, int] = {}
		for peer: Variant in crew["paddlers"]:
			var side: Variant = crew["paddlers"][peer]
			if peer is int and _peers.has(peer) and side is int and (side == CrossingSteer.WEST or side == CrossingSteer.EAST):
				paddling[peer] = side
		steer.paddlers = paddling


## Every board's integrity by rider, as plain values (empty off a board route).
func board_values() -> Dictionary:
	var values: Dictionary = {}
	for peer: int in boards:
		values[peer] = boards[peer].value
	return values


## A joiner: the crossing as `snapshot` has it (a checked snapshot, so no sender check here). The
## same state a resync brings, plus the plan if none came, the break, and every rider's body where
## the host has it, kept inside the sea.
func apply_snapshot(snapshot: CrossingSnapshot) -> void:
	if finished:
		return
	if plan == null:
		plan = snapshot.plan
	_apply_state(snapshot.states, snapshot.value, snapshot.elapsed_s, snapshot.boards)
	apply_play(snapshot.play)
	if snapshot.broken:
		_show_broken()
	# a-flote: a raft floated once stays floated once, broken again or not.
	integrity.refloated = integrity.refloated or snapshot.refloated
	var inside: Rect2 = swim_rect()
	for peer: int in _peers:
		var body := body_of(peer)
		if body == null:
			continue
		# Again, for a rider whose body was not under this peer yet when the crossing was built.
		_bind_body(body)
		if snapshot.positions.has(peer):
			body.global_position = snapshot.positions[peer].clamp(inside.position, inside.end)


## Clients: the crossing ended.
@rpc("authority", "call_remote", "reliable")
func receive_result(data: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or finished:
		return
	var received := CrossingResult.from_dict(data)
	if received == null:
		return
	finished = true
	result = received
	ended.emit(result)


func _physics_process(delta: float) -> void:
	advance(delta)


# Clients: every step this peer makes ahead of the host for its own player, and every one it draws of a friend
# (PlayerNet.keep), ends where the host's do. la-borda: on the planks, until the host says they fell.
# por-donde-viene-la-ola: and off the hull, for whoever swims. A swimmer's that starts on the planks is let be: they
# are on their way over the side.
func _keep_step(body: PlayerBody, from: Vector2) -> void:
	if finished:
		return
	var peer: int = peer_of(body)
	var state: Rider = rider_state(peer)
	if state == Rider.ABOARD or state == Rider.TIED or has_come_aboard(peer):
		# A friend comes and goes over the side in the host's words: only one's own steps run ahead of them.
		if body.net.role == PlayerNet.Role.PREDICTED and vessel_of(peer).intact():
			DeckEdge.keep_on(deck_rect_of(peer), body)
	elif state == Rider.IN_WATER and _off_hulls(from) == from:
		body.global_position = _off_hulls(body.global_position)


func _process(delta: float) -> void:
	_scroll_px = fmod(_scroll_px + tuning.scroll_tiles_per_s * TILE_PX * route.speed_multiplier * delta, TILE_PX * 4.0)
	# Clients run the host's clock and position forward between messages, so hazards slide smoothly.
	if plan != null and not finished and is_inside_tree() and not multiplayer.is_server():
		var gone_s: float = delta * sail.pace(self) * fe.pace(self)
		elapsed_s = minf(elapsed_s + maxf(gone_s - _wait_s, 0.0), plan.length_s)
		_wait_s = maxf(_wait_s - gone_s, 0.0)
		fe.count(self, delta)
		steer.extrapolate(delta, tuning)
		# deriva-a-la-vista: and the drift, at the rate the host's mode names.
		drift.extrapolate(self, delta)
		ropes.grow(delta)
		# la-mano-al-que-cayo: the climb points and pull handles too, or this peer's player in the water
		# reads no way back aboard, and one aboard is never told to pull a friend in.
		_refresh_points()

func _fire(event: CrossingBeat) -> void:
	match event.kind:
		CrossingBeat.Kind.SQUALL_WARN:
			var weather := WeatherManager.sky.weather
			if weather.pending == null and (weather.current == null or weather.current.id != &"squall"):
				weather.warn_weather(&"squall")
		CrossingBeat.Kind.SQUALL:
			_squall()
		CrossingBeat.Kind.SWELL:
			swell.land(self, event)
		CrossingBeat.Kind.CUTTER:
			# el-guardacostas: the cutter's pass runs every step (`cutter.step`), not at its time.
			pass
		CrossingBeat.Kind.FISHERMAN:
			# el-canal-68: his tow is in the plan already; his beat carries his lines (CrossingHud), his
			# boat (CrossingFishermanLook) and his motor (RunSounds).
			pass
		_:
			threats.resolve(event, self)


# The squall hits the vessel, or every board, once and, on a route a squall dumps from, throws in
# every rider who is not tied down.
func _squall() -> void:
	# vela-de-lona: a sail still set rips in the blow.
	sail.on_squall(self)
	# fogon-a-bordo: and puts the stove out.
	stove.douse(self)
	hit_every_vessel(tuning.squall_hit * route.squall_damage_multiplier * bail_factor(ModifierData.Stat.VESSEL_SQUALL_DAMAGE))
	if not route.dump_triggers.has(RouteData.DumpTrigger.SQUALL):
		return
	for peer: int in _peers:
		if rider_state(peer) == Rider.ABOARD:
			throw_in(peer)


# On a route a shark attack dumps from, `riders` aboard and not tied go into the water.
func _shark_dump(riders: Array[int]) -> void:
	if not route.dump_triggers.has(RouteData.DumpTrigger.SHARK_ATTACK):
		return
	for peer: int in riders:
		if rider_state(peer) == Rider.ABOARD:
			throw_in(peer)


## a-flote: whether the broken raft can float again: a raft's shared deck, broken once, the crossing
## running and the tuning on. Every peer reads it from the state it has.
func can_refloat() -> bool:
	return route != null and route.vessel == DataEnums.Vessel.RAFT and not route.riders_swim \
		and not is_board_route() and integrity.has_integrity() and integrity.broken \
		and not integrity.refloated and tuning.refloat_count > 0 and not finished


## a-flote: whether rider `peer` can float the raft again: in the water, alive, carrying the wood, or
## (lo-prometido) a piece of it when the rest is in the bags of friends in the water.
func can_refloat_by(peer: int) -> bool:
	var own: int = _wood_of(peer)
	return can_refloat() and own > 0 and maxi(own, _wood_in_water()) >= tuning.refloat_count


# The wood that floats a raft in the bag of rider `peer`, 0 unless they are alive in the water with their line up.
func _wood_of(peer: int) -> int:
	var body := body_of(peer)
	if body == null or body.meters.dead or rider_state(peer) != Rider.IN_WATER or (is_instance_valid(_session) and _session.is_dropped(peer)):
		return 0
	return body.inventory.count_id(tuning.refloat_item)


# lo-prometido: the wood of everybody in the water. A client knows only its own bag, so the host says the number.
func _wood_in_water() -> int:
	if not multiplayer.is_server():
		return wood_shared
	var pieces: int = 0
	for peer: int in _peers:
		pieces += _wood_of(peer)
	return pieces


## Host: a-flote, rider `peer` lashes their wood into the wreck and the raft floats again at
## `refloat_integrity`, its deck back under the riders' feet, for the climb aboard. False, changing
## nothing, when they cannot (`can_refloat_by`).
func refloat_by(peer: int) -> bool:
	if not can_refloat_by(peer):
		return false
	# Their own wood first, then the friends' in the water, in rider order.
	var asked: int = tuning.refloat_count
	for giver: int in [peer] + _peers.filter(func(other: int) -> bool: return other != peer):
		var pieces: int = mini(_wood_of(giver), asked)
		if pieces > 0 and body_of(giver).inventory.remove_id(tuning.refloat_item, pieces):
			asked -= pieces
	if not integrity.refloat(tuning.refloat_integrity):
		return false
	_raise_deck()
	_clinging.clear()
	_dirty = true
	return true


# Every peer: a floated raft's deck comes back where it sank, with its toldo's shade, and no leaks.
func _raise_deck() -> void:
	sea.fill_rect(_deck_cells(), DataEnums.Terrain.BEACH)
	_shade_deck()
	_sync_plug_points()


# Clients: the host says the broken raft floats again.
func _show_refloated() -> void:
	if not integrity.broken or not integrity.has_integrity():
		return
	integrity.broken = false
	integrity.refloated = true
	_raise_deck()


# A broken vessel throws everyone in, the tied included, and nobody can climb back.
func _on_broke() -> void:
	_sink_deck()
	leaks.clear_vessel(0)
	ropes.fall_slack()
	_sync_plug_points()
	for peer: int in _peers:
		throw_in(peer)
	_grab_wreck()
	_dirty = true


# el-salvavidas: a raft's inner tubes float on after it breaks. The first `wreck_floats` riders in the
# water who wear no float of their own cling to one for the rest of the crossing.
func _grab_wreck() -> void:
	if route == null or route.vessel != DataEnums.Vessel.RAFT:
		return
	var left: int = tuning.wreck_floats
	for peer: int in _peers:
		if left <= 0:
			return
		var body := body_of(peer)
		if body == null or body.meters.dead or rider_state(peer) != Rider.IN_WATER or Flotador.worn(body) != null:
			continue
		_clinging[peer] = true
		left -= 1


# Clients: who clings now; anyone who is no rider is left out, a malformed list changes nothing.
func _read_clinging(held: Variant) -> void:
	if not held is Array:
		return
	_clinging.clear()
	for peer: Variant in held:
		if peer is int and _peers.has(peer):
			_clinging[peer] = true


## el-salvavidas: whether `peer` clings to a broken raft's inner tube.
func clinging(peer: int) -> bool:
	return _clinging.has(peer)


# The float row `body` swims with: their own, else the wreck's tube while they cling to it.
func _float_row(body: PlayerBody) -> FloatRow:
	var own: FloatRow = Flotador.worn(body)
	if own != null or not _clinging.has(peer_of(body)):
		return own
	var rows := FloatTable.standard()
	return rows.row_for(tuning.wreck_float_item) if rows != null else null


# Clients: the host says the vessel broke; the deck's cells are deep water here too.
func _show_broken() -> void:
	if integrity.broken or not integrity.has_integrity():
		return
	integrity.broken = true
	_sink_deck()
	leaks.clear_vessel(0)
	ropes.fall_slack()
	_sync_plug_points()


func _sink_deck() -> void:
	sea.fill_rect(_deck_cells(), DataEnums.Terrain.DEEP)
	_unshade_deck()


# The toldo's shade over the deck's cells while the raft has one (island-stop D7): the meters read it
# aboard as they read the hut's shade on land.
func _shade_deck() -> void:
	if deck_shaded():
		sea.set_shaded(_deck_cells())


func _unshade_deck() -> void:
	var cells := _deck_cells()
	for y: int in range(cells.position.y, cells.end.y):
		for x: int in range(cells.position.x, cells.end.x):
			sea.shaded.erase(Vector2i(x, y))


func _add_board(peer: int, index: int) -> void:
	var board := VesselIntegrity.create(float(route.vessel_integrity))
	board.broke.connect(_on_board_broke.bind(board))
	boards[peer] = board
	if board.intact():
		sea.fill_rect(_board_cells(index), DataEnums.Terrain.BEACH)


# A broken board sinks and throws only its own rider in; nobody climbs back onto it.
func _on_board_broke(board: VesselIntegrity) -> void:
	var peer: int = _board_owner(board)
	if peer == 0:
		return
	_sink_board(peer)
	leaks.clear_vessel(peer)
	_sync_plug_points()
	throw_in(peer)
	_dirty = true


# The rider whose board `board` is (it follows a rejoined rider to their new peer), or 0.
func _board_owner(board: VesselIntegrity) -> int:
	for peer: int in boards:
		if boards[peer] == board:
			return peer
	return 0


func _sink_board(peer: int) -> void:
	sea.fill_rect(_board_cells(maxi(_peers.find(peer), 0)), DataEnums.Terrain.DEEP)


# Clients: the host says this board broke; its cells are deep water here too.
func _show_board_broken(peer: int) -> void:
	var board := boards.get(peer) as VesselIntegrity
	if board == null or board.broken or not board.has_integrity():
		return
	board.broken = true
	_sink_board(peer)


# Host: the next intact board in rider order from the turn, wrapping round; 0 when none is left.
func _next_board() -> int:
	for step: int in _peers.size():
		var slot: int = (_board_turn + step) % _peers.size()
		var board := boards.get(_peers[slot]) as VesselIntegrity
		if board != null and board.intact():
			_board_turn = slot + 1
			return _peers[slot]
	return 0


func _tick_rider(peer: int, delta: float) -> void:
	var body := body_of(peer)
	if body == null:
		return
	if body.meters.dead:
		_set_state(peer, Rider.DEAD)
		return
	var state: Rider = rider_state(peer)
	# la-borda: a walk stops at the deck's edge; only one that goes on pushing steps off it.
	if (state == Rider.ABOARD or state == Rider.TIED) and _walked_off(peer, body, delta):
		throw_in(peer)
		state = rider_state(peer)
	if state == Rider.IN_WATER:
		_swim(body, delta)
	var inside: Rect2 = swim_rect()
	body.global_position = body.global_position.clamp(inside.position, inside.end)
	# por-donde-viene-la-ola: this is the place the others hear of. PlayerNet noted it before a swimmer was put off the hull,
	# and steps that had come in a heap took them up to ten pixels into it.
	body.net.net_position = body.position


# A vessel afloat holds a walk at its edge a moment; with none under them a rider is in the sea at once.
func _walked_off(peer: int, body: PlayerBody, delta: float) -> bool:
	if vessel_of(peer).intact():
		return edge.leaves(self, peer, body, delta)
	return TerrainQuery.is_water(sea.terrain_at(body.cell()))


# Keeping up with the vessel is swimming whether or not the rider moves; with no energy left the
# rider floats and drowns.
func _swim(body: PlayerBody, delta: float) -> void:
	# relleno-de-goma: a float worn on the body halves what the water takes; el-salvavidas: so does
	# clinging to a broken raft's tube.
	var row: FloatRow = _float_row(body)
	body.meters.spend_energy(_swim_drain_per_s(row) * delta)
	# equipment: a worn life vest keeps a rider with no energy afloat (FLOAT_AT_ZERO_ENERGY).
	if body.meters.energy <= EPSILON_S and not Equipo.has_capability(body, DataEnums.Capability.FLOAT_AT_ZERO_ENERGY):
		body.meters.harm(tuning.drown_health_per_s * (row.drown_factor if row != null else 1.0) * delta, DeathCause.DROWNING)
	body.global_position = _off_hulls(body.global_position)


func _swim_drain_per_s(row: FloatRow) -> float:
	return tuning.pace_drain_per_s * route.swim_drain_multiplier * (row.sea_drain_factor if row != null else 1.0)


## a-bordo-no: how many seconds of strength rider `peer` has left in the water before they start to drown, as
## every peer reads it; INF for whoever is not in it, floats without any (a life vest), or is down: they can do
## nothing about it and have no Salud left to lose.
func strength_left_s(peer: int) -> float:
	var body := body_of(peer)
	if body == null or rider_state(peer) != Rider.IN_WATER or finished:
		return INF
	if body.meters.dead or body.meters.downed or body.meters.last_stand or Equipo.has_capability(body, DataEnums.Capability.FLOAT_AT_ZERO_ENERGY):
		return INF
	var drain: float = _swim_drain_per_s(_float_row(body))
	return body.meters.energy / drain if drain > 0.0 else INF


# A deck or board is not walkable from the water: a swimmer on it is moved to its nearest edge.
func _off_hulls(point: Vector2) -> Vector2:
	if integrity.intact() and deck_rect().has_point(point):
		point = _edge_outside(point, deck_rect())
	for peer: int in boards:
		var board := deck_rect_of(peer)
		if boards[peer].intact() and board.has_point(point):
			point = _edge_outside(point, board)
	return point


func _edge_outside(point: Vector2, deck: Rect2) -> Vector2:
	var gaps: Array[float] = [point.x - deck.position.x, deck.end.x - point.x, point.y - deck.position.y, deck.end.y - point.y]
	var nearest: int = gaps.find(gaps.min())
	match nearest:
		0:
			return Vector2(deck.position.x - EDGE_GAP_PX, point.y)
		1:
			return Vector2(deck.end.x + EDGE_GAP_PX, point.y)
		2:
			return Vector2(point.x, deck.position.y - EDGE_GAP_PX)
	return Vector2(point.x, deck.end.y + EDGE_GAP_PX)


func _enter_rider(peer: int, index: int) -> void:
	var aboard: bool = vessel_of(peer).has_integrity()
	_states[peer] = Rider.ABOARD if aboard else Rider.IN_WATER
	_points[peer * 2] = _make_point(RescuePoint.Kind.CLIMB, peer, tuning.climb_hold_s)
	_points[peer * 2 + 1] = _make_point(RescuePoint.Kind.PULL, peer, tuning.pull_hold_s)
	var body := body_of(peer)
	if body == null:
		return
	_bind_body(body)
	body.global_position = _spot(index) if aboard else deck_center() + Vector2(0.0, _apart(index))
	_apply_flags()


# A rider's body swims on this sea, with its camera kept to it. What it was saying was of the beach.
func _bind_body(body: PlayerBody) -> void:
	if body.terrain != sea:
		CoopSession.fall_silent(body)
	body.terrain = sea
	body.swim_energy_factor = 0.0
	body.hold_inside(Rect2i(sea_rect()))
	body.room = body.room.intersection(swim_rect())
	body.net.keep = _keep_step


func _make_point(kind: RescuePoint.Kind, swimmer: int, hold_s: float) -> RescuePoint:
	var point := RescuePoint.new()
	point.kind = kind
	point.swimmer = swimmer
	point.crossing = self
	point.hold_time_s = hold_s
	point.enabled = kind == RescuePoint.Kind.LASH
	point.position = deck_center()
	# crossing "Which job a press takes": a swimmer to pull outranks flotsam, leaks and paddles.
	if kind == RescuePoint.Kind.PULL:
		point.priority = tuning.pull_priority
	point.interacted.connect(_on_point_used.bind(point))
	add_child(point)
	return point


func _on_point_used(by: Node, point: RescuePoint) -> void:
	if not multiplayer.is_server() or not by is PlayerBody:
		return
	# las-letras-en-su-sitio: the ring of a job that this rider can no longer do is gone (PressTimer.keeps), and so is what
	# the hold would have done: untie them under a swell that was called meanwhile, or pull with whoever fell in.
	if not point.usable_by(by):
		return
	var user: int = peer_of(by as PlayerBody)
	match point.kind:
		RescuePoint.Kind.LASH:
			if rider_state(user) == Rider.TIED:
				untie(user)
			else:
				tie(user)
		RescuePoint.Kind.PADDLE:
			if steer.paddlers.get(user, 0) != point.side:
				_dirty = true
			steer.start(user, point.side)
		RescuePoint.Kind.PLUG:
			if leaks.plug(point.target_id):
				bailers[user] = elapsed_s + tuning.achique_window_s
				_dirty = true
				_sync_plug_points()
		RescuePoint.Kind.GRAB:
			take_flotsam(point.target_id, user)
		RescuePoint.Kind.SHOO:
			shoo_shark(point.target_id)
		RescuePoint.Kind.REFLOAT:
			refloat_by(user)
		_:
			bring_aboard(point.swimmer)


# Climb points sit at the edge of the swimmer's own deck (the shared one, or their board) nearest
# them, pull handles on the swimmer; both are on only while the swimmer is in the water within 1
# tile and that vessel is intact. Every peer (the host each step, a client each frame): the prompt is
# picked from the points this peer has.
func _refresh_points() -> void:
	if is_instance_valid(_lash):
		_lash.enabled = integrity.intact()
	if is_instance_valid(_refloat_point):
		_refloat_point.global_position = deck_center()
		_refloat_point.enabled = can_refloat()
	_refresh_play_points()
	var reach_px: float = tuning.reach_tiles * TILE_PX
	for peer: int in _peers:
		var body := body_of(peer)
		var climb := _points[peer * 2] as RescuePoint
		var pull := _points[peer * 2 + 1] as RescuePoint
		var deck := deck_rect_of(peer)
		var swimming: bool = not has_come_aboard(peer) and body != null and rider_state(peer) == Rider.IN_WATER and vessel_of(peer).intact()
		climb.enabled = false
		pull.enabled = swimming
		if body == null:
			continue
		pull.global_position = body.global_position
		var edge: Vector2 = body.global_position.clamp(deck.position, deck.end)
		climb.global_position = edge
		climb.enabled = swimming and body.global_position.distance_to(edge) <= reach_px


# coop-reconnect: a rider who rejoined plays under a new peer, and their slot (so their deck spot),
# state and rescue points follow. Runs on every peer: the session re-binds on the host and, through
# `rebind_player`, on each client.
func _on_player_rebound(old_peer: int, new_peer: int, _body: PlayerBody) -> void:
	var slot: int = _peers.find(old_peer)
	if slot < 0:
		return
	_peers[slot] = new_peer
	if _states.has(old_peer):
		_states[new_peer] = _states[old_peer]
		_states.erase(old_peer)
	if _clinging.has(old_peer):
		_clinging[new_peer] = true
		_clinging.erase(old_peer)
	if boards.has(old_peer):
		boards[new_peer] = boards[old_peer]
		boards.erase(old_peer)
	if steer.paddlers.has(old_peer):
		steer.paddlers[new_peer] = steer.paddlers[old_peer]
		steer.paddlers.erase(old_peer)
	for paddle: RescuePoint in _paddles:
		if paddle.swimmer == old_peer:
			paddle.swimmer = new_peer
	leaks.rename_vessel(old_peer, new_peer)
	if lookout == old_peer:
		lookout = new_peer
	if bailers.has(old_peer):
		bailers[new_peer] = bailers[old_peer]
		bailers.erase(old_peer)
	overboard.rebind(old_peer, new_peer)
	swell.rebind(old_peer, new_peer)
	ropes.rebind(old_peer, new_peer)
	troll.rebind(old_peer, new_peer)
	stove.rebind(old_peer, new_peer)
	bottle.rebind(old_peer, new_peer)
	fardo.rebind(old_peer, new_peer)
	var ride := CrossingRide.of(self)
	if ride != null:
		ride.rebind(old_peer, new_peer)
	for encounter: CrossingEncounter in encounters:
		encounter.rebind(old_peer, new_peer)
	if _bow_s.has(old_peer):
		_bow_s[new_peer] = _bow_s[old_peer]
		_bow_s.erase(old_peer)
	for leak_id: int in _plug_points:
		if _plug_points[leak_id].swimmer == old_peer:
			_plug_points[leak_id].swimmer = new_peer
	for index: int in taken:
		if taken[index] == old_peer:
			taken[index] = new_peer
	# lo-que-ya-llevaba: a rock that has cut them does not cut them again.
	for index: int in _cut:
		PeerBook.rename(_cut[index], old_peer, new_peer)
	for offset: int in 2:
		var point := _points.get(old_peer * 2 + offset) as RescuePoint
		_points.erase(old_peer * 2 + offset)
		if point != null:
			point.swimmer = new_peer
			_points[new_peer * 2 + offset] = point
	_dirty = true
	_apply_flags()


func _set_state(peer: int, state: Rider) -> void:
	if _states.get(peer) == state:
		return
	_states[peer] = state
	_dirty = true
	_apply_flags()


# Clients: the host's rider states (riders only, in range), clock, vessel and boards (riders'
# boards only, finite values, in range), from a resync or a snapshot.
# por-donde-viene-la-ola: a word that took a little longer than the last one carries a time this peer has shown
# already. Going back over it would show again what is over (a call taken back, a piece that slides out
# from under the hull), so the clock stands until the host's has caught up.
func _apply_state(states: Dictionary, vessel_value: float, time_s: float, board_values: Dictionary = {}) -> void:
	for peer: Variant in states:
		var state: Variant = states[peer]
		if peer is int and state is int and _states.has(peer) and state >= 0 and state < Rider.size():
			_states[peer] = state
	var ahead_s: float = elapsed_s - time_s
	_wait_s = ahead_s if ahead_s > 0.0 and ahead_s < CLOCK_WAIT_S else 0.0
	if _wait_s == 0.0:
		elapsed_s = time_s
	if integrity.has_integrity():
		integrity.value = clampf(vessel_value, 0.0, integrity.maximum)
		if integrity.value <= 0.0:
			_show_broken()
		elif integrity.broken:
			# a-flote: a broken raft with integrity again was floated by the host.
			_show_refloated()
	for peer: Variant in board_values:
		var value: Variant = board_values[peer]
		if not peer is int or not boards.has(peer) or not (value is float or value is int) or not is_finite(float(value)):
			continue
		var board: VesselIntegrity = boards[peer]
		board.value = clampf(float(value), 0.0, board.maximum)
		if board.value <= 0.0:
			_show_board_broken(peer)
	_apply_flags()


# Tied riders cannot move; every rider's swim drain is the crossing's, on every peer.
func _apply_flags() -> void:
	for peer: int in _peers:
		var body := body_of(peer)
		if body != null:
			body.pinned = rider_state(peer) == Rider.TIED
			body.swim_energy_factor = 0.0


# Host: the recipients still connected (a dropped peer is skipped; if it rejoins it is a new peer
# that gets the snapshot).
func _connected_recipients() -> Array[int]:
	var connected: PackedInt32Array = _session.multiplayer.get_peers() if is_instance_valid(_session) else PackedInt32Array()
	var list: Array[int] = []
	for peer: int in _recipients:
		if connected.has(peer):
			list.append(peer)
	return list


func _send_state() -> void:
	_dirty = false
	_resync_left_s = RESYNC_S
	for peer: int in _connected_recipients():
		receive_state.rpc_id(peer, _states.duplicate(), integrity.value, elapsed_s, board_values(), play_state())
	_steer_sent = steer.position


# Host: each shark pass whose warning time has come gets its fin spot and its shark (crossing
# "Shooing the shark"; creatures-ai "Crossing reef shark"). A pass in the first seconds is warned at
# once, with whatever lead is left.
func _warn_sharks() -> void:
	for index: int in plan.events.size():
		var beat := plan.events[index] as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SHARK_PASS or fins.has(index) or shooed.has(index):
			continue
		if elapsed_s < beat.time_s - tuning.shark_lead_s - early_lead_s() - EPSILON_S or elapsed_s >= beat.time_s - EPSILON_S:
			continue
		# coop-hands "Vigía": a fin the lookout saw before its usual warning.
		if elapsed_s < beat.time_s - tuning.shark_lead_s - EPSILON_S:
			early[index] = true
		var spot: Vector2 = fin_spot(beat)
		fins[index] = spot
		threats.warn(beat, self, spot)
		_dirty = true
	_sync_shoo_points()


# Every peer: a shoo point on each warned fin, until its strike or its shooing.
func _sync_shoo_points() -> void:
	for index: int in fins:
		var point := _shoo_points.get(index) as RescuePoint
		if point == null:
			point = _make_point(RescuePoint.Kind.SHOO, 0, tuning.shoo_hold_s)
			point.target_id = index
			point.priority = tuning.shoo_priority
			_shoo_points[index] = point
		var beat := plan.beat_at(index) if plan != null else null
		# Half a tile nearer what it circles than the fin, so a rider at the deck's edge reaches it; for a board, on
		# its very edge, so that its rider does from anywhere on it. cada-tabla-su-aleta: that is the way the pass came
		# from, not the middle of the sea, which lies the other way for a board at either end of the row.
		var inward: float = -1.0 if beat != null and beat.side() == CrossingBeat.Side.EAST else 1.0
		point.global_position = fins[index] + Vector2(inward * TILE_PX * (1.0 if is_board_route() else 0.5), 0.0)
		point.enabled = beat != null and elapsed_s < beat.time_s and not shooed.has(index)


# Host (coop-hands "Vigía"): who stands watch. A rider counts while aboard, untied, on their feet,
# connected, not paddling and within reach of their bow spot; after `vigia_stand_s` of that they
# are the lookout, and stay it until they stop counting (the first such rider in rider order when
# the watch is free). While there is one, or with the raft's lamp lit, each rock and debris within the
# lead of its usual warning is called early.
func _watch_bow(delta: float) -> void:
	var paddling: Array[int] = _active_paddlers()
	var reach_px: float = tuning.vigia_reach_tiles * TILE_PX
	var standing: Array[int] = []
	for peer: int in _peers:
		var body := body_of(peer)
		var on_watch: bool = body != null and rider_state(peer) == Rider.ABOARD and not body.downed \
			and not body.meters.dead and vessel_of(peer).intact() and not paddling.has(peer) \
			and not (is_instance_valid(_session) and _session.is_dropped(peer)) \
			and body.global_position.distance_to(bow_spot(peer)) <= reach_px
		_bow_s[peer] = _bow_s.get(peer, 0.0) + delta if on_watch else 0.0
		if _bow_s[peer] >= tuning.vigia_stand_s - EPSILON_S:
			standing.append(peer)
	var watch: int = lookout if standing.has(lookout) else (standing[0] if not standing.is_empty() else 0)
	if watch != lookout:
		lookout = watch
		_dirty = true
	var lead: float = maxf(early_lead_s(), tuning.lamp_lead_s if farol_lit() else 0.0)
	if lead <= 0.0:
		return
	for index: int in plan.events.size():
		var beat := plan.events[index] as CrossingBeat
		if (beat.kind != CrossingBeat.Kind.ROCK and beat.kind != CrossingBeat.Kind.DEBRIS) or early.has(index):
			continue
		var usual_s: float = beat.time_s - tuning.hazard_lead_s
		if elapsed_s >= usual_s - lead - EPSILON_S and elapsed_s < usual_s - EPSILON_S:
			early[index] = true
			_dirty = true


# Host: each open leak drains its vessel (crossing "Leaks").
func _drain_leaks(delta: float) -> void:
	if leaks.list.is_empty():
		_crew_leak = -1
		return
	var bailed: float = bail_factor(ModifierData.Stat.VESSEL_LEAK_RATE)
	for leak: Dictionary in leaks.list.duplicate():
		var vessel_peer: int = leak["vessel"]
		var vessel: VesselIntegrity = boards.get(vessel_peer) as VesselIntegrity if vessel_peer != 0 else integrity
		if vessel != null and vessel.intact():
			vessel.hit(tuning.leak_drain_per_s * bailed * delta)
	_crew_plugs(delta)


# Host, vale-la-pena: a companion aboard who plugs leaks (Papo) closes the shared deck's oldest one once
# it has been at it for its time; the next takes as long again. Boards carry no companion.
func _crew_plugs(delta: float) -> void:
	var at: int = -1
	for leak: Dictionary in leaks.list:
		if leak["vessel"] == 0:
			at = leak["id"]
			break
	# lo-que-dice-la-regla: somebody else plugged the one they were at: the next takes them their whole time.
	if at != _crew_leak:
		_crew_leak = at
		_crew_plug_s = 0.0
	if at < 0 or not integrity.intact():
		_crew_plug_s = 0.0
		return
	var wait_s: float = CompanionSkill.plug_wait(CompanionSkill.blocks_aboard(self, _peers))
	if wait_s <= 0.0:
		return
	_crew_plug_s += delta
	if _crew_plug_s < wait_s:
		return
	leaks.plug(at)
	_dirty = true
	_sync_plug_points()


# Every peer: one plug point on each open leak, for the riders aboard that vessel.
func _sync_plug_points() -> void:
	var open_ids: Array[int] = []
	for leak: Dictionary in leaks.list:
		var id: int = leak["id"]
		open_ids.append(id)
		var point := _plug_points.get(id) as RescuePoint
		if point == null:
			point = _make_point(RescuePoint.Kind.PLUG, leak["vessel"], tuning.plug_hold_s)
			point.target_id = id
			point.priority = tuning.plug_priority
			point.enabled = true
			_plug_points[id] = point
		point.global_position = leak_position(leak)
	for id: int in _plug_points.keys():
		if not open_ids.has(id):
			_plug_points[id].queue_free()
			_plug_points.erase(id)


# Every peer: a grab point on each flotsam piece, following it down its lane and kept on the side
# of the piece nearer the deck, enabled while it floats on the sea untaken.
func _refresh_grab_points() -> void:
	if plan == null:
		return
	for index: int in plan.events.size():
		var beat := plan.events[index] as CrossingBeat
		if beat.kind != CrossingBeat.Kind.FLOTSAM:
			continue
		var point := _grab_points.get(index) as RescuePoint
		if point == null:
			point = _make_point(RescuePoint.Kind.GRAB, 0, tuning.grab_hold_s)
			point.target_id = index
			point.priority = tuning.grab_priority
			_grab_points[index] = point
		var at: Vector2 = beat_center(beat)
		var met := encounter_of(tuning.flotsam_piece(beat.extra))
		if met != null and met.tuning.hailed:
			# la-balsa-de-al-lao: another raft is hailed from the rail on its side, however far it goes by.
			var rail := deck_rect()
			at = Vector2(rail.end.x if at.x > rail.get_center().x else rail.position.x, rail.get_center().y)
		else:
			at.x -= signf(at.x - deck_center().x) * TILE_PX * 0.5
		point.global_position = at
		point.enabled = not taken.has(index) and beat_on_sea(beat) and (met == null or not met.is_closed(self))


# Host: a swimmer who touches a passing piece takes it. el-fardo: not the bale, which is hauled
# aboard with a hold from the deck.
func _touch_flotsam() -> void:
	for index: int in plan.events.size():
		var beat := plan.events[index] as CrossingBeat
		if beat.kind != CrossingBeat.Kind.FLOTSAM or taken.has(index) or not beat_on_sea(beat):
			continue
		if tuning.flotsam_piece(beat.extra) == fardo.tuning.item_id:
			continue
		var at: Vector2 = beat_center(beat)
		for peer: int in _peers:
			var body := body_of(peer)
			if body == null or rider_state(peer) != Rider.IN_WATER or body.global_position.distance_to(at) > TILE_PX * 0.5:
				continue
			if take_flotsam(index, peer):
				break


# Every peer: where the crossing-gameplay points sit and whether they are on, from the state this
# peer has (the host each step, a client each frame), so a client's prompts follow the host's.
func _refresh_play_points() -> void:
	_refresh_grab_points()
	overboard.refresh(self)
	swell.refresh(self)
	troll.refresh(self)
	stove.refresh(self)
	# A fin's shoo point is on from its warning to its strike, unless it was shooed.
	for index: int in _shoo_points:
		var beat := plan.beat_at(index) if plan != null else null
		_shoo_points[index].enabled = beat != null and elapsed_s < beat.time_s and not shooed.has(index)
	for paddle: RescuePoint in _paddles:
		var vessel: VesselIntegrity = vessel_of(paddle.swimmer) if paddle.swimmer != 0 else integrity
		paddle.enabled = vessel.intact()
		if paddle.swimmer != 0:
			var board := deck_rect_of(paddle.swimmer)
			paddle.global_position = board.get_center() + Vector2(paddle.side * BOARD_PADDLE_PX, 0.0)


# Host: the lateral position to every recipient at most every STEER_SEND_S while it changes.
func _send_steer(delta: float) -> void:
	_steer_send_left_s -= delta
	if _steer_send_left_s > 0.0 or (steer.velocity == 0.0 and steer.position == _steer_sent):
		return
	_steer_send_left_s = STEER_SEND_S
	_steer_sent = steer.position
	for peer: int in _connected_recipients():
		receive_steer.rpc_id(peer, steer.to_array(), elapsed_s)


# Host: the riders whose paddling counts now: aboard and untied, still holding interact, within
# reach of a paddle on the side they paddle and not dropped. So a rider who walks off the paddle
# with the button held, or whose game stops sending mid-hold, stops paddling, and the current takes
# the vessel back to the line.
func _active_paddlers() -> Array[int]:
	var active: Array[int] = []
	for peer: int in steer.paddlers:
		if rider_state(peer) != Rider.ABOARD:
			continue
		var body := body_of(peer)
		if body == null or not body.intent.interact_held:
			continue
		if is_instance_valid(_session) and _session.is_dropped(peer):
			continue
		if _paddle_in_reach(body, peer, steer.paddlers[peer]):
			active.append(peer)
	return active


func _paddle_in_reach(body: PlayerBody, peer: int, side: int) -> bool:
	for paddle: RescuePoint in _paddles:
		if paddle.side != side or (paddle.swimmer != 0 and paddle.swimmer != peer):
			continue
		if body.global_position.distance_to(paddle.global_position) <= PlayerBody.HOLD_REACH_PX:
			return true
	return false


## piedra-al-frente: whether `peer` has a vessel afloat with a paddle.
func may_paddle(peer: int) -> bool:
	return not _paddles.is_empty() and vessel_of(peer).intact()


## piedra-al-frente: whether `peer` holds a paddle now, as any peer sees its own rider.
func is_at_paddle(peer: int) -> bool:
	var body := body_of(peer)
	if body == null or not body.intent.interact_held or rider_state(peer) != Rider.ABOARD or not may_paddle(peer):
		return false
	return _paddle_in_reach(body, peer, CrossingSteer.WEST) or _paddle_in_reach(body, peer, CrossingSteer.EAST)


## la-gente-se-mueve: the side `peer` paddles on now (CrossingSteer.WEST or EAST), or 0, on every peer: the
## host's own list, or on a client the one the host sent. A rider away from that paddle, tied or in the
## water does not paddle.
func paddling_side(peer: int) -> int:
	var side: int = steer.paddlers.get(peer, 0)
	if side == 0 or rider_state(peer) != Rider.ABOARD:
		return 0
	var body := body_of(peer)
	return side if body != null and _paddle_in_reach(body, peer, side) else 0


# Two paddles on the shared deck, just inside its west and east edges; or two beside each board,
# for that board's rider. Swimmers' routes have none.
func _make_paddles() -> void:
	if is_board_route():
		for peer: int in _peers:
			for side: int in [CrossingSteer.WEST, CrossingSteer.EAST]:
				_paddles.append(_make_paddle(side, peer))
		return
	if not integrity.has_integrity():
		return
	for side: int in [CrossingSteer.WEST, CrossingSteer.EAST]:
		var paddle := _make_paddle(side, 0)
		paddle.position = deck_center() + Vector2(side * (DECK_TILES.x * TILE_PX * 0.5 - PADDLE_INSET_PX), 0.0)
		_paddles.append(paddle)


func _make_paddle(side: int, owner_peer: int) -> RescuePoint:
	var paddle := _make_point(RescuePoint.Kind.PADDLE, owner_peer, 0.0)
	paddle.side = side
	paddle.enabled = true
	if owner_peer != 0:
		paddle.position = deck_rect_of(owner_peer).get_center() + Vector2(side * BOARD_PADDLE_PX, 0.0)
	return paddle


# Host: each rock or debris on the sea cuts each swimmer it passes over, once (crossing "Hazards and
# swimmers"): a rock takes health and starts bleeding, debris takes less.
func _cut_swimmers() -> void:
	for index: int in plan.events.size():
		var beat := plan.events[index] as CrossingBeat
		if (beat.kind != CrossingBeat.Kind.ROCK and beat.kind != CrossingBeat.Kind.DEBRIS) or beat.is_sargassum():
			continue
		if absf(beat.time_s - elapsed_s) > tuning.hazard_lead_s + 1.0:
			continue
		var size := Vector2(beat_width_tiles(beat), 1.0) * TILE_PX
		var rect := Rect2(beat_center(beat) - size * 0.5, size).grow(CUT_SLACK_PX)
		for peer: int in _peers:
			if rider_state(peer) != Rider.IN_WATER:
				continue
			var body := body_of(peer)
			if body == null or body.meters.dead or not rect.has_point(body.global_position):
				continue
			var already: Array = _cut.get(index, [])
			if already.has(peer):
				continue
			already.append(peer)
			_cut[index] = already
			if beat.kind == CrossingBeat.Kind.ROCK:
				body.meters.harm(tuning.rock_cut_health, DeathCause.WATERSPOUT if beat.is_waterspout() else DeathCause.ROCK)
				body.meters.set_status(DataEnums.Status.BLEEDING, true)
			else:
				body.meters.harm(tuning.debris_cut_health, DeathCause.DEBRIS)


## Host (el-guardacostas "The cutter's chase and ram"): the cutter rammed the vessel. Every living
## rider is captured, aboard the cutter, and the crossing ends caught; the capture rules decide the
## rest: with nobody left free, La captura, then a release or the previous island; with a free player
## left, the riders are taken (guardacostas-stealth "Taken captives").
func catch_all() -> void:
	if finished or not multiplayer.is_server():
		return
	var rammed: Array[PlayerBody] = []
	for peer: int in _peers:
		var body := body_of(peer)
		if body != null and not body.meters.dead:
			body.set_captive(true, null, true)
			body.spot_meter.clear()
			rammed.append(body)
	var scene := CaptureScene.of(self)
	if scene != null:
		# la-avioneta: the American cutter's own scene. Only when this ram leaves nobody free: a scene
		# asked for and never played would stage the next capture at sea.
		if CaptureRules.free_count(CaptureRules.members_of(CoopSession.of(self))) == 0:
			scene.play_next(cutter.tuning.capture_dialogue_id, CaptureScene.Backdrop.AMERICAN_CUTTER if cutter.tuning.american else CaptureScene.Backdrop.CUBAN_CUTTER)
		# Before the crossing ends: the island that loads then lands whoever is taken.
		scene.on_rowed_out(rammed, _shore_px())
	_finish(true)


# Host: the landing beach of the island the party left (session coordinates): where a taken rider's
# secret items are laid.
func _shore_px() -> Vector2:
	var travel := IslandTravel.of(CoopSession.of(self))
	if travel == null or travel.island == null or travel.island.built.landing_cells().is_empty():
		return Vector2.ZERO
	return IslandLayout.cell_center(travel.island.built.landing_cells()[0])


func _finish(caught: bool = false) -> void:
	finished = true
	result = CrossingResult.new()
	result.caught = caught
	result.route_id = route.id
	result.integrity = integrity.value
	result.broken = integrity.broken
	result.maximum = integrity.maximum
	result.launched = integrity.started
	result.fittings = fittings.duplicate()
	result.drift_offset_tiles = drift.offset_tiles
	for encounter: CrossingEncounter in encounters:
		if encounter.state > 0:
			result.helped.append(encounter.tuning.piece_id)
	# fogon-a-bordo: what is left on the stove lands with the raft (the host's own result only).
	result.stove = stove.to_land(self)
	# tarp-sail, gulf-stream: carried past the next island, every living rider struggles ashore spent.
	var overshot: bool = drift.overshot(route)
	for peer: int in _peers:
		var spent := body_of(peer)
		if overshot and spent != null and not spent.meters.dead:
			spent.meters.spend_energy(drift.tuning.overshoot_energy)
	# marisol: what is left to hold up a companion who cannot swim when the vessel broke.
	if integrity.broken and route.vessel == DataEnums.Vessel.RAFT:
		result.tubes_left = maxi(tuning.wreck_floats - _clinging.size(), 0)
	for peer: int in _peers:
		var body := body_of(peer)
		var state: Rider = rider_state(peer)
		if body == null:
			continue
		if not body.meters.dead and Flotador.worn(body) != null:
			result.floats_worn += 1
		result.riders[peer] = {
			"health": body.meters.health,
			"energy": body.meters.energy,
			"aboard": state == Rider.ABOARD or state == Rider.TIED,
			"dead": body.meters.dead,
		}
		if boards.has(peer):
			result.riders[peer]["board"] = boards[peer].value
			result.riders[peer]["board_broken"] = boards[peer].broken
		body.pinned = false
		# la-practica: a crossing finished alive is Navegación practice, more for a longer one.
		if not body.meters.dead and not caught:
			Practica.award(body, DataEnums.Skill.NAVIGATION, PracticaTuning.CROSSING, plan.length_s)
	for peer: int in _connected_recipients():
		receive_result.rpc_id(peer, result.to_dict())
	ended.emit(result)


func _deck_cells() -> Rect2i:
	var top_left := Vector2i((deck_rect().position / TILE_PX).floor())
	return Rect2i(top_left, DECK_TILES)


func _deck_spot(index: int) -> Vector2:
	return deck_center() + Vector2(_apart(index), 0.0)


# cual-es-cual: the place of the riders' row that is furthest from everybody aboard now: where somebody who turns up at
# sea, or climbs back, hides nobody. The rest are no longer where they began, nor as many.
func _clear_spot() -> Vector2:
	var best: float = 0.0
	var room: float = -1.0
	for x: int in range(-int(PARTY_ROW_PX / 2.0), int(PARTY_ROW_PX / 2.0) + 1):
		var nearest: float = INF
		for peer: int in _peers:
			var body: PlayerBody = body_of(peer)
			if body != null and rider_state(peer) in [Rider.ABOARD, Rider.TIED]:
				nearest = minf(nearest, body.global_position.distance_to(deck_center() + Vector2(x, 0.0)))
		# The nearest to the middle, of those as good.
		if nearest > room + 0.01 or is_equal_approx(nearest, room) and absf(x) < absf(best):
			best = x
			room = nearest
	return deck_center() + Vector2(best, 0.0)


# How far from the middle rider slot `index` starts. cual-es-cual: a party in a row round the middle, or the two in
# front hide the one behind them; alone, where a crossing always began.
func _apart(index: int) -> float:
	if _peers.size() < 2:
		return -1.5 * SPACING_PX
	return (index - (_peers.size() - 1) / 2.0) * minf(PARTY_SPACING_PX, floorf(PARTY_ROW_PX / (_peers.size() - 1)))


# Where rider slot `index` stands aboard: the middle of their board, or their spot on the deck.
func _spot(index: int) -> Vector2:
	return _board_rect(index).get_center() if is_board_route() else _deck_spot(index)


# Board slot `index`: 1x2 tiles on the deck's rows, the row of boards centred on the sea.
func _board_cells(index: int) -> Rect2i:
	var span: int = BOARD_STEP_TILES * (_peers.size() - 1) + BOARD_TILES.x
	var first: int = floori((SEA_TILES.x - span) / 2.0)
	var top_left := Vector2i((origin / TILE_PX).floor()) + Vector2i(first + BOARD_STEP_TILES * index, 0)
	top_left.y = _deck_cells().position.y
	return Rect2i(top_left, BOARD_TILES)


func _board_rect(index: int) -> Rect2:
	var cells := _board_cells(index)
	return Rect2(Vector2(cells.position) * TILE_PX, Vector2(cells.size) * TILE_PX)
