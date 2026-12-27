class_name MonteAmbience
extends Node
## el-monte-suena: one per peer, under the run's HUD beside RunSounds. It reads the island's terrain
## around this peer's own player (ShoreEar, from the layout every peer holds) and asks AudioManager
## for three place beds:
## - the surf, louder the nearer the sea and heard from the side the sea lies on (its own side bus,
##   AudioManager.set_loop_pan), so in the dark the ear finds the shore;
## - the inland bed (fronds, a cicada), by the growth around the listener, lower at night;
## - the lagoon, by the distance to still water;
## - cada-cayo-suena: the bed of each ground that has one (MonteTuning.beds): the mangrove's by day and
##   its frogs at night, the waves on a cliff from the sea's side; los-rincones: the crackle of the reef flats, a
##   wreck's iron, the river on its own island, and the one cay where no compass settles.
## On a crossing, and for a player who is dead with nobody to watch or gone, all are silent (the sea loop of
## RunSounds is the sea there); a crab hears those of the beach it walks on. It writes nothing to the session or its bodies, adds no synced
## property or RPC and draws no random number, so it never changes the simulation and works the same
## solo and offline.

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: MonteTuning = null
## Where the levels go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## This peer's sky, read each frame; tests replace it.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
## los-rincones: what the island this peer stands on goes by (its layout's or chain's id, and its variant's); the
## shell gives it.
var island_source: Callable = func() -> Array[StringName]: return []
## The last reading, for checks.
var reading: ShoreEar.Reading = ShoreEar.Reading.new()

var _bound: bool = false
var _read_cell: Vector2i = Vector2i.ZERO
var _read_terrain: TerrainQuery = null
var _has_reading: bool = false


func _init() -> void:
	name = "MonteAmbience"


func _process(_delta: float) -> void:
	step()


func _exit_tree() -> void:
	if _bound and tuning != null:
		_send(0.0, 0.0, 0.0, 0.0)
		_send_beds(false, false)


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = load(MonteTuning.STANDARD_PATH) as MonteTuning
	_has_reading = false
	_bound = true
	step()


## One frame: reads the ground when the listener has changed tile, and sends the three levels.
func step() -> void:
	if not _bound or tuning == null or not is_instance_valid(session):
		return
	var ground: TerrainQuery = _ground()
	if ground == null:
		_send(0.0, 0.0, 0.0, 0.0)
		_send_beds(false, false)
		return
	var cell: Vector2i = EarSpot.cell(session, local_peer)
	if not _has_reading or cell != _read_cell or ground != _read_terrain:
		reading = ShoreEar.read(ground, cell, tuning)
		_read_cell = cell
		_read_terrain = ground
		_has_reading = true
	var night: bool = phase_source.call() == DataEnums.DayPhase.NIGHT
	_send(tuning.surf_at(reading.sea_tiles) * tuning.surf_through(ground.terrain_at(cell)), tuning.surf_pan(reading.sea_lean),
		tuning.monte_at(reading.green_share, night), tuning.lagoon_at(reading.lagoon_tiles))
	_send_beds(true, night)


# cada-cayo-suena: each ground's bed at its level, or silent for no `listener`.
func _send_beds(listener: bool, night: bool) -> void:
	var out: Node = audio if audio != null else AudioManager
	if not is_instance_valid(out) or not out.has_method(&"has_loop"):
		return
	var island: Array[StringName] = []
	if listener:
		island.assign(island_source.call())
	for i: int in tuning.beds.size():
		var bed: PlaceBed = tuning.beds[i]
		if not out.call(&"has_loop", bed.id):
			continue
		var level: float = bed.level_at(reading.bed_tiles[i], night) if listener and i < reading.bed_tiles.size() and bed.belongs_on(island) else 0.0
		if bed.of_the_sea and level > 0.0:
			level *= tuning.surf_at(reading.sea_tiles)
			if out.has_method(&"set_loop_pan"):
				out.call(&"set_loop_pan", bed.id, tuning.surf_pan(reading.sea_lean))
		out.call(&"set_loop_level", bed.id, level)


func _send(surf: float, pan: float, monte: float, lagoon: float) -> void:
	var out: Node = audio if audio != null else AudioManager
	if not is_instance_valid(out) or not out.has_method(&"has_loop"):
		return
	if out.call(&"has_loop", tuning.surf_id):
		if surf > 0.0 and out.has_method(&"set_loop_pan"):
			out.call(&"set_loop_pan", tuning.surf_id, pan)
		out.call(&"set_loop_level", tuning.surf_id, surf)
	if out.call(&"has_loop", tuning.monte_id):
		out.call(&"set_loop_level", tuning.monte_id, monte)
	if out.call(&"has_loop", tuning.lagoon_id):
		out.call(&"set_loop_level", tuning.lagoon_id, lagoon)


# The ground this peer hears, or null for none: that of its player while they stand on an island (alive, with a body, on
# no crossing), or of whoever they watch. la-orilla-del-cangrejo: a crab is ashore, whomever its player watched.
func _ground() -> TerrainQuery:
	if EarSpot.as_crab(session, local_peer):
		return session.terrain
	var body: PlayerBody = EarSpot.body(session, local_peer)
	if not is_instance_valid(body) or body.meters == null or body.meters.dead or body.left_island:
		return null
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() and crossing.peers().has(EarSpot.peer(session, local_peer)):
			return null
	return body.terrain
