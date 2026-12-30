class_name ConcursoKeeper
extends Node2D
## el-concurso (island-generation "The radio contest at El Loco's cave"; coop-networking "The radio
## contest on every peer"): the Miami station's contest on El Loco's radio, on the island the party
## stands on. The island furnishes it when the contest's set piece fits the island's chain
## (SetPieceSites.fits: the rocky key), the island holds the piece's POI (the radio cave, whose anchor is
## where the radio stands), the piece's roll holds for the island (SetPieceSites.rolled) and the run has
## not won it yet: a session child at the same path on every peer, gone with the island's other
## furniture.
## - Host: the show starts at the first moment the piece's clock trigger holds (at night, from 21:00 to
##   01:00) while a player is on the island, once a stay, and stays on the air for the piece's
##   `duration_s`; every client in the run hears it start with the seconds left.
## - Every peer: counts the show's seconds down, reads that it started (a joiner during the show reads
##   nothing) and, when it ran out with no call, that somebody else won; a player off the island reads
##   neither. Its view draws the radio's glow and notes and plays its music.
## - The radio (ConcursoRadio) is offered while the show is on the air to a player who can act and
##   carries what the piece's choice needs (the VHF). Host: a call held to its end there wins: the
##   choice's effects with the caller as actor (the VHF spent, the fisherman's flag, Ánimo for the
##   players near), the choice's run flag (the run never stands the contest again), every client told;
##   the show is over and the flag's line is the win's line.
## It lays nothing, calls no patrol and moves nothing of the island's. Solo: the peer is the host and
## nothing is sent.

## The show went on the air on this peer (`live`: as it began, not caught up on a join).
signal on_air_started(live: bool)
## The show is over on this peer: won by a call, or run out.
signal show_over(won: bool)

enum State { WAITING, ON_AIR, WON, LOST }

const NAME: StringName = &"Concurso"
const RADIO_NAME: StringName = &"Radio"
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
const NO_CELL: Vector2i = Vector2i(-1, -1)
## HUD lines (HudText.lines).
const ON_AIR_LINE: StringName = &"concurso_on_air"
const LOST_LINE: StringName = &"concurso_lost"
## A sanity bound on the seconds left from a message.
const MAX_LEFT_S: float = 3600.0

var tuning: ConcursoTuning = null
var piece: SetPieceData = null
## The choice a call takes (its needs and its effects).
var choice: ChoiceData = null
var words: HudText = HudText.load_default()
## The cell the radio stands on: the anchor of the piece's POI (the cave mouth).
var cell: Vector2i = NO_CELL
var state: State = State.WAITING
## Seconds the show has left on this peer while it is on the air.
var left_s: float = 0.0
## The clock the host reads: the session's climate unless a test hands its own.
var climate: ClimateState = null
## Shows aired and calls won on this peer, and the HUD lines it said (tests, the run bot).
var shows: int = 0
var calls_won: int = 0
var said: Array[StringName] = []
## Host: show messages sent to clients (live, and to joiners).
var sent_count: int = 0
var radio: ConcursoRadio = null
var view: ConcursoView = null

var _session: CoopSession = null


## Every peer: the contest of the island `index` (1-based) of `session`'s run, on the island `built` of
## `chain`, or null when its set piece does not fit the chain, the island holds none of its POIs, its
## roll does not hold there (never at run seed 0) or the run has already won it.
static func furnish(session: CoopSession, built: IslandLayout, index: int, chain: ChainData) -> ConcursoKeeper:
	if session == null or built == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	var of_tuning: ConcursoTuning = ConcursoTuning.standard()
	var of_piece: SetPieceData = piece_of(of_tuning)
	var at: Vector2i = anchor_of(of_piece, built)
	if at == NO_CELL or not stands(of_piece, chain, run_seed, index):
		return null
	if not SetPieceSites.taken(session.run_record, of_piece).is_empty():
		return null
	var keeper := ConcursoKeeper.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, at)
	return keeper


## The set piece `of_tuning` airs, or null.
static func piece_of(of_tuning: ConcursoTuning, catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if of_tuning == null or content == null or not content.has_entry(SET_PIECES, of_tuning.piece_id):
		return null
	return content.get_entry(SET_PIECES, of_tuning.piece_id) as SetPieceData


## The choice `id` of `of_piece`, or null.
static func choice_of(of_piece: SetPieceData, id: StringName) -> ChoiceData:
	if of_piece == null:
		return null
	for candidate: ChoiceData in of_piece.choices:
		if candidate != null and candidate.id == id:
			return candidate
	return null


## Where the radio stands on `built`: the anchor of the first of `of_piece`'s POIs the island stands
## (the radio cave), or NO_CELL.
static func anchor_of(of_piece: SetPieceData, built: IslandLayout) -> Vector2i:
	if of_piece == null or built == null:
		return NO_CELL
	for poi_id: StringName in of_piece.required_poi_ids:
		if built.poi_cells.has(poi_id):
			return built.poi_cells[poi_id]
	return NO_CELL


## Whether the contest stands on the island `index` of the run `run_seed`, of `chain`.
static func stands(of_piece: SetPieceData, chain: ChainData, run_seed: int, index: int) -> bool:
	return SetPieceSites.fits(of_piece, chain) and SetPieceSites.rolled(of_piece, run_seed, index)


## The contest of `session`'s island, or null.
static func of(session: CoopSession) -> ConcursoKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as ConcursoKeeper


## Every peer: follows the contest of `session` (null in unit tests: then it is the host and sends
## nothing), its radio on `at_cell`.
func setup(session: CoopSession, at_cell: Vector2i) -> void:
	_session = session
	tuning = ConcursoTuning.standard() if tuning == null else tuning
	piece = piece_of(tuning)
	choice = choice_of(piece, tuning.choice_id)
	cell = at_cell
	if radio == null:
		radio = ConcursoRadio.new()
		radio.name = RADIO_NAME
		radio.setup(self, tuning.call_hold_s)
		radio.position = IslandLayout.cell_center(cell)
		radio.interacted.connect(_on_called)
		add_child(radio)
	if view == null:
		view = ConcursoView.new()
		add_child(view)
		view.bind(self)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	step(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Whether the show is on the air on this peer.
func on_air() -> bool:
	return state == State.ON_AIR


## `delta` seconds: the host waits for the show's moment and starts it; every peer counts it down; the
## host ends it when it runs out.
func step(delta: float) -> void:
	match state:
		State.WAITING:
			# Its moment waits while nobody is on the island (the party put to sea before the night).
			if is_host() and clock_holds() and _anyone_on_the_island():
				start_show()
		State.ON_AIR:
			left_s = maxf(left_s - delta, 0.0)
			if left_s <= 0.0 and is_host():
				_close(false)


## Whether every clock condition of the piece's trigger holds now on the host's clock (only clock
## conditions are read, as the apagón reads its own); with no trigger, at once.
func clock_holds() -> bool:
	if piece == null:
		return false
	var clock: ClimateState = climate if climate != null else (_session.climate if _session != null else null)
	if clock == null:
		return piece.trigger_conditions.is_empty()
	for condition: ConditionData in piece.trigger_conditions:
		if condition == null or not ConditionCheck.clock_holds(condition, clock):
			return false
	return true


## Host: the show goes on the air now, for the piece's length; every client in the run hears it.
func start_show() -> void:
	if state != State.WAITING or piece == null:
		return
	_air(maxf(piece.duration_s, 0.0), true)
	for peer: int in _peers_in_run():
		receive_on_air.rpc_id(peer, left_s)
		sent_count += 1


## Whether `body` may call the station now: the show is on the air, and `body` can act on the island
## (alive, on their feet, nobody's captive) and carries what the call's choice needs (the VHF).
func can_call(body: PlayerBody) -> bool:
	if state != State.ON_AIR or choice == null or not NpcRole.can_act(body) or body.captive:
		return false
	if not DroneKeeper.on_the_island(body):
		return false
	return ConditionCheck.all_hold(choice.needs, body)


## Host: `body`'s call was held to its end. Won when it may still call: the choice's effects with
## `body` as actor, its run flag, every client told; the show is over.
func called(body: PlayerBody) -> void:
	if not is_host() or not can_call(body):
		return
	state = State.WON
	calls_won += 1
	if _session != null and _session.run_record != null:
		_session.run_record.set_flag(SetPieceSites.flag_of(piece.id, choice.id))
	for effect: EffectData in EffectApplier.rolled(choice.effects, body, piece.id):
		EffectApplier.apply(effect, body, body, piece.id)
	for peer: int in _peers_in_run():
		receive_over.rpc_id(peer, true)
		sent_count += 1
	_over(true)


## Clients: the host put the show on the air with `left` seconds to run.
@rpc("authority", "call_remote", "reliable")
func receive_on_air(left: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or state != State.WAITING or not _valid_left(left):
		return
	_air(left, true)


## Clients, a joiner or a player back in the run: the show the host has on the air, `left` seconds to
## run. No line.
@rpc("authority", "call_remote", "reliable")
func receive_on_air_state(left: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or state != State.WAITING or not _valid_left(left):
		return
	_air(left, false)


## Clients: the show is over, `won` by a call or run out.
@rpc("authority", "call_remote", "reliable")
func receive_over(won: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or state != State.ON_AIR:
		return
	_over(won)


func _air(left: float, live: bool) -> void:
	state = State.ON_AIR
	left_s = left
	shows += 1
	if radio != null:
		radio.enabled = true
	if live:
		_say(ON_AIR_LINE)
	on_air_started.emit(live)


# Host: the show ran out (`won` false) or was won; every client told.
func _close(won: bool) -> void:
	if state != State.ON_AIR:
		return
	for peer: int in _peers_in_run():
		receive_over.rpc_id(peer, won)
		sent_count += 1
	_over(won)


func _over(won: bool) -> void:
	state = State.WON if won else State.LOST
	left_s = 0.0
	if radio != null:
		radio.enabled = false
	# A win's line is the fisherman flag's, read on every peer as every flag line is.
	if not won:
		_say(LOST_LINE)
	show_over.emit(won)


func _on_called(by: Node) -> void:
	var body := by as PlayerBody
	if body != null:
		called(body)


# This peer's player reads `key` while on the island: at sea, or gone by a route, it reads nothing.
func _say(key: StringName) -> void:
	if not _own_on_the_island():
		return
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))


# Host: a joiner or a player back in the run hears the show while it is on the air, after the world
# state that loads its island.
func _send_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or peer == HOST_ID or state != State.ON_AIR:
		return
	if not multiplayer.get_peers().has(peer):
		return
	receive_on_air_state.rpc_id(peer, left_s)
	sent_count += 1


static func _valid_left(left: float) -> bool:
	return is_finite(left) and left >= 0.0 and left <= MAX_LEFT_S


# Whether any player of the session is on the island (with no session, a test's host: yes).
func _anyone_on_the_island() -> bool:
	if _session == null:
		return true
	for peer: int in _session.peer_ids():
		if DroneKeeper.on_the_island(_session.body(peer)):
			return true
	return false


# Whether this peer's own player is on the island (with no session or out of the tree, a test's: yes).
func _own_on_the_island() -> bool:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return true
	return DroneKeeper.on_the_island(_session.body(_session.multiplayer.get_unique_id()))


# Host: the clients with a player in this run.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers
