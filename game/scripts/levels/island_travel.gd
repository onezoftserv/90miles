class_name IslandTravel
extends Node
## The run's island keeper (escape-routes "Split parties", crossing "Arrival"): a child of the
## session that holds the island the session is on and moves the whole party to the next one. A
## session runs one live level, so a rider whose crossing ended waits out of play (held, hidden,
## meters frozen) until nobody living is left on the island and no crossing is running; then the
## host asks every peer, in one reliable call, to free the old island and what it put in the
## session, build the next one from its layout, land every player on the cell the host picked for
## them (ArrivalScatter: the landing cells, or a scattered beach cell for a wider route such as the
## board's) with the health and energy they had, beach an intact raft and place the pick-ups. A client never loads an
## island on its own: it only follows the host's call (and, joining late, the host's world state).
## Exactly 1 player never waits: their crossing ending is the whole condition.
##
## la-travesia "The journey": an island on the run's journey (`journey.tres`) leads to the journey's
## next island, whatever its layout names; leaving the journey's last island with a living rider is
## the final crossing, which lands the party (`landed`, `journey_landed`) and ends the run. An island
## that is not the journey's island at its index (a test fixture, a dev scene) follows its layout's
## `next_island`; an off-graph cay that names none returns to the journey. Every arrival loosens the
## beached raft's lashings ("Las amarras").
##
## los-rumbos: a stop of the journey may be a fork, where the run seed offers more than one island
## (Journey.offers). The party has one heading per fork (`headings`, the host's, kept by every peer):
## every crossing that leaves goes there, whatever its route, because a session runs one live island.
## Any player turns it at the island's arrow (RumboPost); it holds once a crossing has left.

## How a run ended other than by landing or by everyone's death, as the world state tells a joiner.
enum Ended {
	NO,
	OFF_CHAIN,
	DEVUELTO,
	STAYED,
}

## What the party's state asks for.
enum Outcome {
	## Someone living is still on the island, or in a crossing.
	PLAYING,
	## Nobody is left playing here, riders wait, and the island names a next one.
	TRAVEL,
	## Nobody is left playing here and there is nowhere to go: the run is over.
	OVER,
}

## Every peer: the next island is built, furnished and the players are on it.
signal island_loaded(loaded: SandbarIsland)
## Every peer (guardacostas-capture "Release at the next island"): the party was released from an
## island that names no next one, so every player has left it and the run is over, as leaving it by a
## route is. The shell shows the run summary.
signal left_the_chain
## Every peer, once (la-travesia "The journey"): the party has landed at the journey's last mile.
## `check()` answers OVER from then on, and the shell shows the summary.
signal journey_landed
## Host (marisol): a capture's outcome is about to move the whole party, onward (a release) or back
## (a restart). The companion keeper takes every companion on the island along.
signal party_moving(onward: bool)
## Every peer (los-rumbos): the party's heading for the stop of `index` is now `island_id`; `by_peer`
## turned it (0 when nobody did: a joiner hearing the host's headings).
signal heading_changed(index: int, island_id: StringName, by_peer: int)
## Every peer (los-rumbos): a crossing has left the island, so the heading of the fork ahead holds.
signal heading_held
## Host (la-pausa-larga): the party is about to land; `landing` is all that `land_again` needs to land it so
## another time, and nothing of the landing has happened yet.
signal landing_due(landing: Dictionary)

## Loaded when an island is built, not preloaded: half the game names this class, the island's own scripts
## among them, so a preload here can ask for the scene while it is still loading and keep an empty one.
const ISLAND_SCENE_PATH: String = "res://scenes/levels/sandbar_island.tscn"
## The session's own nodes, which stay when an island's furniture goes. The world event bus is the
## session's (guardacostas-stealth decision 8), so it stays too: the next island's spawner and patrol
## boats listen to it. The identify game's keeper (fruta-roja) stays as well: the plants the party
## has named stay named for the whole run, and the HUD keeps hearing it. So does this peer's map
## (el-mapa): it starts a blank map of each new island by itself. The lights' keeper (lo-mismo-pa-todos)
## clears itself on each travel and rolls the new island's smoulder dice from the run's seed; freed with
## the furniture, it came back a frame later with random ones.
const SESSION_NODES: Array[StringName] = [
	&"Players", &"PlayerSpawner", &"Entities", &"EntitySpawner", &"Pickups", &"PickupSpawner",
	&"WorldEvents", &"CaptureScene", &"IdentifyKeeper", &"MapKeeper", &"LightKeeper",
	Cangrejos.NODE_NAME, Suertes.NODE_NAME, Llegadas.NODE_NAME, SinGasolina.NODE_NAME, SeguirSin.NODE_NAME, AlBate.NODE_NAME,
	# se-te-ve-en-el-cuerpo: freed with the furniture, only the host would make it again, when it has something to tell.
	Giving.NODE_NAME,
]
const RAFT_NAME: StringName = &"Raft"
## escape-routes "Split parties" (dropped-teammate-state): once dropped players still on the island
## are all that keep waiting riders from landing, each one's time left is cut to at most this.
const DROPPED_HOLD_S: float = 30.0
## a-oscuras-se-carga: the longest the party waits for the host's screen to get dark.
const DARK_MS: int = 1000

## The island the session is on (it sits beside the session, in the same parent).
var island: SandbarIsland
var session: CoopSession
## How many islands the party has stood on this run, the sandbar being 1 (run summary totals): the
## highest index in the history (guardacostas-capture "Island history"), so a restart or a second
## arrival never counts an island twice. A joiner takes the host's number.
var islands_reached: int = 1
## The run's islands in order, with their index (guardacostas-capture design.md §8). Every peer
## appends from the host's travel message, which carries the index; only the host asks previous().
var history: IslandHistory = IslandHistory.new()
## True on every peer once the party has landed at mile 90 (la-travesia "The journey").
var landed: bool = false
## True on every peer once the run ended as `devuelto` (el-estrecho): the whole party was caught on
## the final crossing.
var devuelto: bool = false
## los-que-se-quedan: true on every peer once the party chose to stay with the storm key's family. No
## landing, no loss, and no next island: the run is over.
var stayed: bool = false
## los-rumbos: the heading the party chose at each fork, by the index of the stop it is for (the
## host's; every peer keeps the host's copy). A fork with none, or with one the run is not offered,
## heads for its first offer (`heading_for`).
var headings: Dictionary[int, StringName] = {}
## seguir-la-aguja: the stops whose departure the party turned away from the needle, by the index of
## the island it leaves (the host's; every peer keeps the host's copy). With both pieces carried the
## crossing follows the needle to the cay unless the stop it leaves is here.
var needle_declined: Dictionary[int, bool] = {}

# The results of the crossings that ended since the island loaded.
var _results: Array[CrossingResult] = []
## marisol: the results of the crossings that ended before this island loaded (what `_results` held
## then), so whoever lands with the island (the companion keeper) can read how its crossing went.
var landed_results: Array[CrossingResult] = []
## lo-que-acaba-de-pasar (every peer): the raft that brought the party to this island is no more: it broke up at
## sea, or came ashore whole and the landing took it apart.
var came_in_pieces: bool = false
# Peers a joiner or rejoined player is told are waiting; held as their bodies appear.
var _waiting_peers: Array[int] = []
var _travel_queued: bool = false
## Host (a-oscuras-se-carga): whether this peer's screen is still getting dark, so that the island is built
## where nobody sees the picture stand still. The shell sets it; unset, nothing waits.
var is_dimming: Callable = Callable()
# When the travel that waits for the dark was first due, or 0.
var _due_ms: int = 0
# The party was released from the last island by a capture, not by a crossing: that is no landing.
var _off_chain: bool = false
## Tests only (island-generator "A mismatched client takes the host's island"): chain templates this
## peer uses in place of the catalog's, by id.
var chain_overrides: Dictionary[StringName, ChainData] = {}
# en-un-dos-por-tres: the islands this run had made ahead, as IslandSource.prepare gave them.
var _asked: Array[String] = []
## sin-esperar-al-salir: whether somebody else sees to the threads this run leaves behind. The shell does: an island
## that nobody will visit goes on being made while the title shows, and closing the game stops it. Unset, as in the
## dev scenes, the run waits for its own as it goes.
var leaves_threads: bool = false
# Client: the travel waiting for the host's text of an island whose hash differs from the host's:
# {island_id, arrivals, raft, index, island_hash}; empty when none.
var _pending: Dictionary = {}
# Client: islands built from the host's text, by island hash.
var _received: Dictionary[String, IslandLayoutData] = {}
# Host (el-cajon): the stacks of the cajón of a raft at sea, by the route it left by; they keep
# turning at the pace they turn carried, and land in the beached raft's locker or are lost.
var _cargo: Dictionary[StringName, Inventory] = {}
## Host (seguir-sin-perder): the pick-ups the last landing laid of what the party brought (a raft that came
## apart, a stew cooked at sea), by instance id: they are not the island's own.
var brought_pickups: Dictionary[int, bool] = {}
# Host (los-restos): what the raft this travel lands leaves on the next island's site when the landing
# wears it to nothing, set by `travel` alone (a capture's restart or release salvages nothing) and
# taken by the `_load` it starts.
var _salvage: Dictionary[StringName, int] = {}
# Host (el-acta): the load about to run comes from a whole-party capture (a restart or a release), so
# the island it builds keeps its patrol in port at first. Set by `_relocate` alone, taken by `_load`.
var _capture_landing: bool = false
# los-rumbos (every peer): a crossing has left the island the party is on, so its heading holds.
var _heading_locked: bool = false
# el-rumbo-puesto (every peer): whether the crossing that locked it left for the cay. Read only while
# `_heading_locked`.
var _locked_detour: bool = false


## The island keeper of `of_session` (its IslandTravel child, whatever its name), or null.
static func of(of_session: CoopSession) -> IslandTravel:
	if of_session == null:
		return null
	for child: Node in of_session.get_children():
		if child is IslandTravel:
			return child as IslandTravel
	return null


## Starts keeping `current` for `for_session`. Call once the session is in the tree.
func setup(for_session: CoopSession, current: SandbarIsland) -> void:
	session = for_session
	island = current
	if history.entries.is_empty() and island.layout != null:
		history.arrive(IslandSource.source_id(island.layout), 1, island.layout.off_graph)
	session.island_travel_requested.connect(_load)
	session.island_text_requested.connect(_on_island_text_requested)
	session.island_text_received.connect(_on_island_text_received)
	session.off_the_chain_requested.connect(end_off_the_chain)
	session.party_travel_requested.connect(_on_party_travel)
	session.capture_state_changed.connect(_on_changed)
	session.player_spawned.connect(_on_player_spawned)
	session.player_rebound.connect(_on_player_rebound)
	session.removal_recorded.connect(_on_removal_recorded)
	session.player_disconnected.connect(_on_player_disconnected)
	session.world_state_received.connect(follow)
	session.join_extras = _join_extras
	for peer_id: int in session.peer_ids():
		_watch(session.body(peer_id))
	# el-estrecho: the capture router's final-crossing seam, and its `devuelto` answered.
	var keeper := CaptureScene.of(session)
	if keeper != null:
		keeper.in_final_crossing = caught_on_final
		# el-trato D8: a release with no island ahead sets the party down where it was caught.
		keeper.has_next_island = func() -> bool: return not next_id().is_empty()
		keeper.run_devuelto.connect(_on_run_devuelto.bind(keeper))
		keeper.devuelto_reached.connect(end_devuelto)
		# el-acta: an outcome that sends the party nowhere sets it down here.
		keeper.released_here.connect(_on_released_here)
	# sin-gasolina: whoever was rowed away is set ashore again where the party landed.
	var sin_gasolina := SinGasolina.of(session)
	sin_gasolina.beach = _free_landing
	island_loaded.connect(func(_loaded: SandbarIsland) -> void:
		sin_gasolina.on_new_island()
		AlBate.of(session).on_new_island())
	prepare_next()


## el-alisio: the chain family (a DataEnums.ChainFamily) of the island the party is on, read from its
## layout, which weighs the host's weather roll; WeatherCycle.NO_FAMILY with no island.
func chain_family() -> int:
	if not is_instance_valid(island) or island.layout == null:
		return WeatherCycle.NO_FAMILY
	return island.layout.chain_family


## la-luz-de-caridad: the variant of its chain the island the party is on is, or &"" on a standard island
## or with none (ConditionCheck asks it by name).
func chain_variant() -> StringName:
	return ChainVariants.variant_id(island.layout) if is_instance_valid(island) else &""


## coop-full-run: the island the party sails to next starts generating on a worker thread now, on
## every peer, so the travel there does not freeze the game (IslandSource.prepare). Nothing until
## the run seed is known (a client hears it with the world state); a handmade island with parajes
## rules is dressed for the run seed the same way (los-parajes).
func prepare_next() -> void:
	if session == null or island == null or island.layout == null:
		return
	var seed_value: Variant = session.world_state.get("run_seed")
	var next: StringName = next_id()
	if not seed_value is int or next.is_empty():
		return
	_asked.append(IslandSource.prepare(next, _next_index(next), seed_value))


# The run is over (or this keeper is freed): with nobody to see to its threads, an island it asked for that is still
# generating is waited for.
func _exit_tree() -> void:
	if not leaves_threads:
		IslandSource.settle_these(_asked)


## A crossing ended with `result` (every peer, from Crossing.ended): its riders wait out of play.
## The host moves the party on when nobody else is left playing.
func crossing_ended(result: CrossingResult) -> void:
	_results.append(result)
	# cada-tabla-su-aleta: a car the sea took is on the bottom, and the guard cannot say later that they sank it. One
	# the cutter rammed is theirs to tell.
	if result.broken and not result.caught:
		_mark_sunk(GameState.content.get_entry(&"routes", result.route_id) as RouteData)
	# el-acta: the party left the island the acta was written on.
	_close_acta()
	for peer_id: int in result.riders:
		var rider := session.body(peer_id)
		if rider != null:
			IslandArrival.hold(rider)
	_on_changed()


# Host: `route`'s vessel went down for good in this run (RouteData.sunk_flag); nothing for one that has no flag.
func _mark_sunk(route: RouteData) -> void:
	if route != null and not route.sunk_flag.is_empty() and session.multiplayer.is_server() and session.run_record != null:
		session.run_record.set_flag(route.sunk_flag)


## con-los-brazos: whether `peer_id` came out of the last crossing they rode, since this island loaded, with
## nothing under them: the shared vessel broken, or their own board. Every peer holds the same results.
func swam_in(peer_id: int) -> bool:
	for index: int in range(_results.size() - 1, -1, -1):
		var ride: Variant = _results[index].riders.get(peer_id)
		if ride is Dictionary:
			return _results[index].broken or (ride as Dictionary).get("board_broken", false) == true
	return false


## la-ultima-parada: the carrier the party came in to the journey's last island, whole, when that island
## does not offer its route (RouteData.offered_on_last_island): it goes no further. Null for any other
## landing. Every peer holds the same results.
func spent_carrier() -> RouteData:
	if not on_last_island():
		return null
	for result: CrossingResult in landed_results:
		var route := GameState.content.get_entry(&"routes", result.route_id) as RouteData
		if route != null and route.beached_on_arrival and not route.offered_on_last_island and _came_whole(result, route):
			return route
	return null


# el-almendron-flotante: whether a carrier's crossing ended with it off the landing: not sunk, not caught and
# not carried past the island.
static func _came_whole(result: CrossingResult, route: RouteData) -> bool:
	return not result.broken and result.integrity > 0.0 and not result.caught and not CrossingDrift.result_overshot(result, route)


## What the party's state asks for now. On the host a TRAVEL answer also starts the travel (after
## this frame, never from inside the signal that asked). A dropped player still on the island (not
## waiting, not in a crossing) keeps it open until removed; once such players are all that keep
## riders waiting, the host cuts each one's time to DROPPED_HOLD_S. A drop never ends the run early.
func check() -> Outcome:
	# guardacostas-capture "Whole-party capture": checked before the island loads or the run ends. A
	# taken captive is held like a rider, so it counts as gone below.
	var keeper := CaptureScene.of(session)
	if keeper != null and keeper.holds_travel():
		return Outcome.PLAYING
	var waiting: int = 0
	var dropped_here: Array[int] = []
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player.meters.dead:
			continue
		if player.left_island:
			waiting += 1
		elif session.is_dropped(peer_id) and not session.has_left(peer_id):
			dropped_here.append(peer_id)
		else:
			return Outcome.PLAYING
	if not dropped_here.is_empty():
		if waiting > 0:
			for peer_id: int in dropped_here:
				session.shorten_drop(peer_id, DROPPED_HOLD_S)
		return Outcome.PLAYING
	if waiting == 0 or stayed or next_id().is_empty():
		if waiting > 0 and not _off_chain and on_last_island():
			# devuelto-para-todos: a final crossing the cutter rammed with the whole party is the host's
			# capture router's to end (devuelto); no peer lands it while that word is on its way.
			if keeper != null and caught_whole_party():
				return Outcome.PLAYING
			_mark_landed()
		return Outcome.OVER
	if session.multiplayer.is_server() and not _travel_queued:
		_travel_queued = true
		_travel_when_idle.call_deferred()
	return Outcome.TRAVEL


## The island this one leads to (la-travesia "The journey"), or empty when leaving it ends the run:
## the journey's next island for an island on the journey; otherwise the layout's `next_island`, and
## for an off-graph cay that names none, the journey's island after the one it was reached from.
## los-rumbos: at a fork, the journey's next island is the party's heading there (`heading_for`).
func next_id() -> StringName:
	if secret_detour():
		return SecretTuning.standard().cay_layout_id
	if _leads_by_journey():
		return heading_for(history.current_index() + 1)
	return island.layout.next_island


## el-cayo-real: whether the crossing out of here lands on the secret cay instead of the journey's next
## island: the needle is offered (`needle_offered`) and the party has not turned this departure away
## from it (seguir-la-aguja: the arrow post's choice; the needle is followed by default). Once a crossing
## has left, what it left with holds, whatever becomes of the pieces (el-rumbo-puesto).
func secret_detour() -> bool:
	if _heading_locked:
		return _locked_detour
	return needle_offered() and not needle_declined.get(history.current_index(), false)


## seguir-la-aguja: whether the party may choose *Seguir la aguja* on leaving this island: it carries
## both pieces (between its players), it stands on a journey island that is not the last, and it has
## not been to the cay this run.
func needle_offered() -> bool:
	if not on_journey() or Journey.is_last(history.current_index()):
		return false
	var tuning: SecretTuning = SecretTuning.standard()
	return not SecretRun.cay_visited(history, tuning) and SecretRun.party_carries_both(session, tuning)


## seguir-la-aguja: what the arrow post can turn the departure to, in its order: the needle (the cay's
## id) when it is offered, then the islands the stop ahead offers (only the next island when it holds
## a single one). More than one is a choice ahead.
func departure_choices() -> Array[StringName]:
	var choices: Array[StringName] = []
	if needle_offered():
		choices.append(SecretTuning.standard().cay_layout_id)
	var offered: Array[StringName] = next_offers()
	if offered.is_empty() and not choices.is_empty():
		var onward: StringName = heading_for(history.current_index() + 1)
		if not onward.is_empty():
			offered.append(onward)
	choices.append_array(offered)
	return choices


## seguir-la-aguja: whether the arrow post has a choice to turn (a fork ahead, or the needle offered).
func choice_ahead() -> bool:
	return departure_choices().size() > 1


## seguir-la-aguja: where the departure goes now: the cay while the detour holds, else the heading.
func departure_choice() -> StringName:
	if secret_detour():
		return SecretTuning.standard().cay_layout_id
	return next_heading()


## hasta-donde-llegaste: miles from Cuba `progress` (0 to 1) of the way through the crossing that leaves this
## island; the island's own mile on the way to or from an off-graph cay, which is no mile further.
func mile_at_sea(progress: float) -> int:
	var here: int = history.current_index()
	if island == null or island.layout.off_graph or secret_detour():
		return Journey.mile_at(here)
	return Journey.mile_between(here, progress)


## Whether the island the party is on is the journey's island at its index (los-rumbos: one its stop
## may hold).
func on_journey() -> bool:
	return island != null and not island.layout.off_graph and Journey.holds(history.current_index(), IslandSource.source_id(island.layout))


# Whether the island after this one is the journey's: on the journey, or on an off-graph cay that
# names no next island (it returns to the journey).
func _leads_by_journey() -> bool:
	if island == null:
		return false
	return on_journey() or (island.layout.off_graph and island.layout.next_island.is_empty())


## los-rumbos: the islands the stop after this one offers the run, the heading's first by default; more
## than one is a fork ahead. Empty when the next island is not the journey's (a fixture, a dev scene)
## or there is none.
func next_offers() -> Array[StringName]:
	if not _leads_by_journey():
		return []
	return Journey.offers(history.current_index() + 1, run_seed())


## los-rumbos: whether a fork lies ahead of the island the party is on.
func fork_ahead() -> bool:
	return next_offers().size() > 1


## el-faro (island-generation "The lighthouse lookout"): what lies ahead of the island the party is on,
## nearest first: one list per stop left on the journey, every island that stop offers the run. Empty
## on the last island, or when the next island is not the journey's (a fixture, a dev scene).
func offers_ahead() -> Array[Array]:
	var ahead: Array[Array] = []
	if not _leads_by_journey():
		return ahead
	for index: int in range(history.current_index() + 1, Journey.island_count() + 1):
		ahead.append(Journey.offers(index, run_seed()))
	return ahead


## los-rumbos: the island the party heads for at the stop of `index`: the heading chosen there while
## the run is offered it, else the stop's first offer; empty past the journey.
func heading_for(index: int) -> StringName:
	var offered: Array[StringName] = Journey.offers(index, run_seed())
	if offered.is_empty():
		return &""
	var chosen: StringName = headings.get(index, &"")
	return chosen if offered.has(chosen) else offered[0]


## los-rumbos: the island the party heads for next: its heading at the stop after this one.
func next_heading() -> StringName:
	return heading_for(history.current_index() + 1)


## los-rumbos: whether the heading of the fork ahead holds: a crossing has already left this island.
func heading_locked() -> bool:
	return _heading_locked


## los-rumbos, every peer: a crossing has left the island (IslandRoutes' route_started), so the heading
## the party set out on holds until the next island.
func lock_heading() -> void:
	if _heading_locked:
		return
	_locked_detour = secret_detour()
	_heading_locked = true
	heading_held.emit()


## los-rumbos, host: the player of `by_peer` turns the party's heading to the next island the fork
## ahead offers (in the order they were dealt, wrapping). Refused (false) with no fork ahead or once a
## crossing has left. Every peer hears the new heading.
func turn_heading(by_peer: int) -> bool:
	if session == null or not session.multiplayer.is_server():
		return false
	if needle_offered():
		return _turn_choice(by_peer)
	var offered: Array[StringName] = next_offers()
	if offered.size() < 2 or _heading_locked:
		return false
	var index: int = history.current_index() + 1
	var now: int = offered.find(heading_for(index))
	var to: StringName = offered[(now + 1) % offered.size()]
	_heading_set.rpc(index, String(to), by_peer)
	return true


# Every peer, from the host: the heading of the stop of `index` is `island_id`. The island it names
# starts generating now, so the crossing there does not wait for it.
@rpc("authority", "call_local", "reliable")
func _heading_set(index: int, island_id: String, by_peer: int) -> void:
	if not Journey.holds(index, StringName(island_id)):
		return
	headings[index] = StringName(island_id)
	heading_changed.emit(index, StringName(island_id), by_peer)
	prepare_next()


# seguir-la-aguja, host: the turn when the needle is offered: the next of `departure_choices` (the
# needle first, then the stop's islands, wrapping). Every peer hears it.
func _turn_choice(by_peer: int) -> bool:
	var choices: Array[StringName] = departure_choices()
	if choices.size() < 2 or _heading_locked:
		return false
	var to: StringName = choices[(choices.find(departure_choice()) + 1) % choices.size()]
	var cay: StringName = SecretTuning.standard().cay_layout_id
	_choice_set.rpc(history.current_index(), to != cay, String(to) if to != cay else "", by_peer)
	return true


# seguir-la-aguja, every peer, from the host: the departure from the island of `from_index` follows
# the needle (`declined` false) or not, and heads for `island_id` when it names one the stop after it
# holds. The island it now leads to starts generating.
@rpc("authority", "call_local", "reliable")
func _choice_set(from_index: int, declined: bool, island_id: String, by_peer: int) -> void:
	needle_declined[from_index] = declined
	if not island_id.is_empty() and Journey.holds(from_index + 1, StringName(island_id)):
		headings[from_index + 1] = StringName(island_id)
	heading_changed.emit(from_index + 1, departure_choice(), by_peer)
	prepare_next()


## Whether leaving this island is the final crossing: it is the journey's last island.
func on_last_island() -> bool:
	return on_journey() and Journey.is_last(history.current_index())


## Whether a crossing that leaves now is the final one: it leaves the journey's last island.
func is_final_crossing() -> bool:
	return on_last_island() and next_id().is_empty()


## cuento-completo: whether the island a crossing that leaves now reaches has sand where the pole of a bottle's note
## stands: every one but the final approach's buoy, and the secret cay, where nobody planted any
## (lo-que-dice-la-regla). True with no island ahead.
func sand_ahead() -> bool:
	var next: StringName = next_id()
	if next == SecretTuning.standard().cay_layout_id:
		return false
	if next.is_empty() or not GameState.content.has_entry(&"chains", next):
		return true
	var chain := GameState.content.get_entry(&"chains", next) as ChainData
	var drawn: ChainVariantData = ChainVariants.pick(chain, _next_index(next), run_seed())
	return ChainVariants.generating(chain, drawn).landing_terrain == DataEnums.Terrain.BEACH


## el-guardacostas: the act (0-based, Journey.act) a crossing that leaves now closes, or −1: the act
## of the island left when the island it reaches belongs to a later one. The final crossing closes
## none here (it ends the journey, not an act).
func closes_act() -> int:
	var next: StringName = next_id()
	if next.is_empty():
		return -1
	var here: int = history.current_index()
	var act_here: int = Journey.act(here)
	return act_here if Journey.act(_next_index(next)) > act_here else -1


## el-canal-68 (content-data "The distance band condition"): the distance band of the island the
## party is on, a DataEnums.DistanceBand: the band of the chain a generated island was made from, the
## coast band for a drawn one (the first sandbar, the coast cay, the secret cay). ConditionCheck asks
## for it by this method's name.
func distance_band() -> int:
	var id: StringName = history.current_id()
	if id.is_empty() or GameState.content == null or not GameState.content.has_entry(&"chains", id):
		return DataEnums.DistanceBand.COAST
	var chain := GameState.content.get_entry(&"chains", id) as ChainData
	return chain.distance_band if chain != null else DataEnums.DistanceBand.COAST


## The ramp stage of the island the party is on (Journey.stage of its index).
func ramp_stage() -> int:
	return Journey.stage(history.current_index())


## el-fardo: the journey index (1-based) of the island the party is on, the one a crossing leaves.
## The crossing asks it by method (it cannot name this class).
func journey_index() -> int:
	return history.current_index()


## Host: loads island `to_id` for everyone, landing every player in the session on the cell
## the host picks for them on the next island's layout (crossing "Arrival scatter"). The beached
## raft arrives with its lashings loosened (la-travesia "Las amarras").
func travel(to_id: StringName) -> void:
	if not session.multiplayer.is_server():
		return
	var cells: Dictionary[int, Vector2i] = {}
	var index: int = _next_index(to_id)
	var resolved: Dictionary = resolve(to_id, index)
	var next_layout: IslandLayoutData = resolved.get("layout")
	if next_layout != null:
		cells = ArrivalScatter.pick(IslandLayout.build(next_layout), _scatter_by_peer(), _landing_seed(to_id), _dead_peers())
	var back: Array[int] = ComeBack.bring(session)
	var arrivals: Dictionary = {}
	for peer_id: int in session.peer_ids():
		var meters := session.body(peer_id).meters
		var arrival: Dictionary = {"health": meters.health, "energy": meters.energy}
		if back.has(peer_id):
			arrival["back"] = true
		if cells.has(peer_id):
			arrival["cell"] = cells[peer_id]
		arrivals[peer_id] = arrival
	_tow_raft()
	_salvage = salvage_kit()
	# el-acta: a crossing's landing is a visit no capture began.
	_close_acta()
	session.travel_to.rpc(String(to_id), index, resolved.get("island_hash", ""), arrivals, arrival_integrity())


# Host (a-remolque): a boat that tows (RouteData.tows_raft) came ashore whole and the party's finished raft
# still stands on the island everyone has left: it came along astern. It lands as a raft that crossed
# untouched: its integrity, less the landing's own wear, its fittings, its stove, its cajón's load and the
# one heavy find beside it. Nothing when a raft that sailed beaches already.
func _tow_raft() -> void:
	var raft := RaftTow.raft_of(session)
	if raft == null or _beached_result() != null or not _results.any(RaftTow.brings):
		return
	raft.call(&"end_job")
	var towed := CrossingResult.new()
	towed.route_id = RaftTow.RAFT_ROUTE
	towed.integrity = raft.get(&"integrity")
	towed.launched = towed.integrity
	towed.maximum = raft.get(&"max_integrity")
	towed.fittings.assign(raft.get(&"fittings"))
	towed.stove = raft.call(&"stove_to_sea")
	var heavy := HeavyLoads.of(session)
	if heavy != null:
		heavy.load_cargo(raft)
	stow_cargo(towed.route_id, raft.call(&"unload_for_crossing"))
	# First, so the last crossing that ended stays the last (`caught_on_final`).
	_results.push_front(towed)


## Host (el-cajon): the stacks of the cajón of the raft that left by `route_id` are at sea with it.
## A second raft that left by the same route before the landing adds its own.
func stow_cargo(route_id: StringName, stacks: Array[InventorySlot]) -> void:
	if stacks.is_empty():
		return
	var hold: Inventory = _cargo.get(route_id)
	if hold == null:
		hold = Inventory.new()
		hold.name = "Cargo_%s" % route_id
		var heavy := hold.tuning.duplicate() as CraftingTuning
		heavy.weight_limit = INF
		hold.tuning = heavy
		hold.slots.clear()
		add_child(hold)
		_cargo[route_id] = hold
	for stack: InventorySlot in stacks:
		hold.slots.append(stack)


## Host (el-cajon): the stacks at sea with the raft that left by `route_id` (tests).
func cargo_of(route_id: StringName) -> Array[InventorySlot]:
	var found: Array[InventorySlot] = []
	var hold: Inventory = _cargo.get(route_id)
	if hold != null:
		found.assign(hold.slots)
	return found


# Host (el-cajon): the cargo the beached raft carried (the sturdiest intact raft's route), and every
# hold emptied: what did not come ashore on a raft is lost.
func _take_cargo() -> Array[InventorySlot]:
	var landed_stacks: Array[InventorySlot] = []
	var best := _beached_result()
	if best != null:
		landed_stacks = cargo_of(best.route_id)
	for hold: Inventory in _cargo.values():
		remove_child(hold)
		hold.queue_free()
	_cargo.clear()
	return landed_stacks


func _physics_process(delta: float) -> void:
	# el-cajon: food in a cajón at sea turns as it turns carried.
	if _cargo.is_empty() or session == null or not session.multiplayer.is_server():
		return
	for hold: Inventory in _cargo.values():
		hold.spoil(delta)


## Host: what the raft beached on the next island has left: the sturdiest intact raft's integrity
## less the lashing wear of the island left (30, plus 5 per ramp stage, less with a companion who knows
## rafts aboard), never below 0. At 0 the raft
## is lost and the next island's site is empty.
func arrival_integrity() -> float:
	var best := _beached_result()
	var left: float = best.integrity if best != null else 0.0
	if left <= 0.0:
		return 0.0
	# vale-la-pena: a companion who knows rafts beaches it with less harm (Papo).
	var riders: Array[int] = []
	riders.assign(best.riders.keys())
	# lo-que-dice-la-regla: a raft that came in tow has none of its own: they sat in the boat that brought it.
	if riders.is_empty():
		for result: CrossingResult in _results.filter(RaftTow.brings):
			riders.append_array(result.riders.keys())
	var wear: float = Experiencia.raft_wear_factor(Experiencia.run_level()) * CompanionSkill.landing_wear(CompanionSkill.blocks_aboard(self, riders))
	return CrossingTuning.standard().worn(left, ramp_stage(), best.launched, best.maximum, wear)


## Host (los-restos, crossing "Salvage from a raft lost to the landing"): what the next island's site
## gets when a raft came ashore whole (the sturdiest intact raft, "Beaching by vessel") and the landing
## wear took it to 0: the tuning's salvage; empty when a raft beaches, or none came ashore.
func salvage_kit() -> Dictionary[StringName, int]:
	var kit: Dictionary[StringName, int] = {}
	if _beached_result() != null and arrival_integrity() <= 0.0:
		kit = CrossingTuning.standard().salvage.duplicate()
	return kit


## The island `island_id` names as island number `index` of this run (island-generator design §6):
## a handmade layout, or the chain's island generated from the run seed. See IslandSource.resolve.
func resolve(island_id: StringName, index: int) -> Dictionary:
	return IslandSource.resolve(island_id, index, run_seed(), null, chain_overrides)


## The run's seed, from the world state the host keeps and every joiner receives (0 when unset).
func run_seed() -> int:
	var value: Variant = session.world_state.get("run_seed", 0)
	return value if value is int else 0


# The index an island reached by a route or a release gets: an off-graph layout keeps the current
# one, anything else (a chain included) is one more.
func _next_index(island_id: StringName) -> int:
	var handmade := GameState.content.get_entry(&"islands", island_id) as IslandLayoutData
	return history.next_index(handmade != null and handmade.off_graph)


## Host: the previous island (guardacostas-capture "Island history"): the last on-graph island before
## this one with a lower index; on island 1, island 1 itself; never the secret cay.
func previous() -> StringName:
	return history.previous()


## Host (guardacostas-capture "Previous island after capture"): the party restarts the previous
## island, rebuilt from its layout and the run seed, every player landing on its landing cells
## (within 5 tiles) with the health and energy they have, and nothing beached.
func restart() -> void:
	if not session.multiplayer.is_server():
		return
	_relocate(previous(), history.previous_index(), false)


## Host (guardacostas-capture "Release at the next island"): the party lands on the next island this
## one names, as a restart does, and it counts as reached. When this island names none, the run ends
## as leaving it does (every peer: `end_off_the_chain`).
func release() -> void:
	if not session.multiplayer.is_server():
		return
	var to_id: StringName = next_id()
	if to_id.is_empty() or resolve(to_id, _next_index(to_id)).is_empty():
		session.end_off_the_chain.rpc()
		return
	_relocate(to_id, _next_index(to_id), true)


## Host (el-estrecho): whether the whole-party capture now came at sea on the final crossing: the
## last crossing that ended since this island loaded ended caught (the cutter's ram), and leaving
## this island is the final crossing. An island capture on the last island is not.
func caught_on_final() -> bool:
	return not _results.is_empty() and (_results.back() as CrossingResult).caught and is_final_crossing()


## devuelto-para-todos: the final crossing ended in the cutter's ram (`caught_on_final`) and nobody in
## the run is left free, so the host's capture router ends the run as devuelto (el-estrecho "Devuelto
## at sea"). Read from the crossing's result, where every living rider of a rammed crossing is a
## captive (Crossing.catch_all), never from the riders' capture flags: those reach a client after the
## crossing's end, and a client that read them would land the party before the host's word came.
func caught_whole_party() -> bool:
	if not caught_on_final():
		return false
	var rammed: CrossingResult = _results.back()
	var members: Array[CaptureRules.Member] = []
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body == null:
			continue
		var member := CaptureRules.member_of(body, session.is_dropped(peer_id))
		if rammed.riders.has(peer_id):
			member.dead = member.dead or rammed.riders[peer_id].get("dead", false) == true
			member.captive = not member.dead
		members.append(member)
	return CaptureRules.is_whole_party(members)


# Host (el-estrecho): the router said `devuelto`; every peer ends the run.
func _on_run_devuelto(keeper: CaptureScene) -> void:
	if session.multiplayer.is_server() and not keeper.returned:
		keeper.end_devuelto.rpc()


## Every peer (el-estrecho "Devuelto"): the run ends as a loss. Every living player is held out of
## play as on a release from the last island (`end_off_the_chain`), which is no landing, so the run
## is OVER and the shell shows the summary. After this frame, so every listener of the same signal
## (the keepsakes' capture count) has heard it before the summary is made.
func end_devuelto() -> void:
	devuelto = true
	end_off_the_chain.call_deferred()


## Every peer (los-que-se-quedan "Staying ends the run"): the whole living party chose to stay. Every
## living player is held out of play and the run is OVER, though the island names a next one: no landing
## and no loss. After this frame, as `end_devuelto`.
func end_stayed() -> void:
	if stayed:
		return
	stayed = true
	end_off_the_chain.call_deferred()


## Every peer, from the host (CoopSession.end_off_the_chain): the party was released from an island
## that names no next one. Every living player is held out of play as a rider on the next shore
## would be, so the run is OVER, and the shell shows the summary.
func end_off_the_chain() -> void:
	_off_chain = true
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player != null and not player.meters.dead:
			IslandArrival.hold(player)
	left_the_chain.emit()


# Host: a TRAVEL_NEXT_ISLAND or TRAVEL_PREVIOUS_ISLAND effect.
func _on_party_travel(onward: bool) -> void:
	party_moving.emit(onward)
	if onward:
		release()
	else:
		restart()


# Host: every player in the session lands on `island_id` at its landing cells in peer order (no
# scatter), with their health and energy, as island number `index`, with no vessel beached. A chain
# is regenerated from the run seed, so the same reference gives the same island. `onward`: a release.
func _relocate(island_id: StringName, index: int, onward: bool = false) -> void:
	# el-que-vuelve: a release lands the party on the next island like a crossing; a restart does not.
	# lo-que-dice-la-regla: the secret cay too, which keeps the number of the island before it.
	var back: Array[int] = []
	if onward:
		back = ComeBack.bring(session)
	var arrivals: Dictionary = {}
	for peer_id: int in session.peer_ids():
		var meters := session.body(peer_id).meters
		arrivals[peer_id] = {"health": meters.health, "energy": meters.energy}
		if back.has(peer_id):
			arrivals[peer_id]["back"] = true
	var resolved: Dictionary = resolve(island_id, index)
	# el-acta: the visit this capture begins has its acta, and its island starts with the patrol in port.
	session.run_record.set_flag(CaptureScene.ACTA_FLAG)
	_capture_landing = true
	session.travel_to.rpc(String(island_id), index, resolved.get("island_hash", ""), arrivals, 0.0)
	_capture_landing = false


# Host (el-acta): the party is on no visit a capture began: the next whole-party capture sends it on or
# back again.
func _close_acta() -> void:
	if session.multiplayer.is_server():
		session.run_record.clear_flag(CaptureScene.ACTA_FLAG)


# Every peer, from the capture keeper (el-acta "A second capture on one visit"): the scene's outcome
# set the party down on the island it was caught on: every living player stands on this island's
# landing cells, as after a restart, with the island as it is. The host sends the island's patrol to
# port.
func _on_released_here() -> void:
	var peers: Array[int] = []
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player != null and not player.meters.dead:
			peers.append(peer_id)
	var positions: Dictionary[int, Vector2] = IslandArrival.landing_positions(island.built, peers)
	for peer_id: int in peers:
		var player := session.body(peer_id)
		player.terrain = island.terrain
		IslandArrival.land(player, positions[peer_id], island.terrain)
	if session.multiplayer.is_server():
		var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
		if spawner != null:
			spawner.send_patrol_to_port()


# sin-gasolina: the first of the island's landing cells that nobody stands on, or the first of all.
func _free_landing() -> Vector2:
	var cells: Array[Vector2i] = island.built.landing_cells()
	if cells.is_empty():
		cells = [island.built.solo_spawn]
	for cell: Vector2i in cells:
		var at: Vector2 = IslandLayout.cell_center(cell)
		var stood_on: bool = session.peer_ids().any(func(peer_id: int) -> bool:
			var body := session.body(peer_id)
			return body != null and not session.off_island(peer_id) and body.position.distance_to(at) < float(IslandLayout.TILE))
		if not stood_on:
			return at
	return IslandLayout.cell_center(cells[0])


## Client: a joiner or rejoined player hears which island the host is on and who waits there. It
## builds the same island, beaches the raft the host has and holds the waiting riders.
func follow(state: Dictionary) -> void:
	if session.multiplayer.is_server():
		return
	var id: Variant = state.get("island")
	var index: Variant = state.get("island_index", history.current_index())
	var island_hash: Variant = state.get("island_hash", &"")
	if not index is int:
		index = history.current_index()
	var wanted: String = String(island_hash) if island_hash is StringName else ""
	# los-parajes: the first island too is the run's own (dressed from the run seed), so a client
	# that built it before it knew the seed builds it again when the host's hash is not its own.
	var moved: bool = id != history.current_id() or index != history.current_index()
	# lo-que-se-perdio: before the load, so the island is built knowing where the party has been.
	_follow_history(state.get("history"))
	if id is StringName and not (id as StringName).is_empty() and (moved or wanted != IslandSource.hash_of(island.layout)):
		var raft: Variant = state.get("raft")
		if CoopSession.is_travel(id, index, wanted):
			_load(id, {}, raft if raft is float else 0.0, index, wanted)
	var islands: Variant = state.get("islands")
	if islands is int and islands >= 1:
		islands_reached = islands
	_follow_headings(state)
	# el-ultimo-en-llegar: the run ended without landing while this peer was away. Known before the
	# crossing's results reach it, so it never marks a landing (and never banks a win).
	var ended: Variant = state.get("ended")
	if ended is int and ended != Ended.NO:
		_off_chain = true
		devuelto = ended == Ended.DEVUELTO
		stayed = ended == Ended.STAYED
	var waiting: Variant = state.get("waiting")
	_waiting_peers.clear()
	if waiting is Array:
		for peer_id: Variant in waiting:
			if peer_id is int:
				_waiting_peers.append(peer_id)
	_hold_waiting()
	prepare_next()


# los-rumbos, client: the host's headings and whether this island's holds, from its world state. A
# heading the stop cannot hold is dropped (the stop then heads for its first offer).
func _follow_headings(state: Dictionary) -> void:
	var chosen: Variant = state.get("headings")
	if chosen is PackedStringArray:
		headings.clear()
		var ids: PackedStringArray = chosen
		for k: int in ids.size():
			var id := StringName(ids[k])
			if Journey.holds(k + 1, id):
				headings[k + 1] = id
	var declined: Variant = state.get("needle_declined")
	if declined is PackedInt32Array:
		needle_declined.clear()
		for from_index: int in declined:
			needle_declined[from_index] = true
	var locked: Variant = state.get("heading_locked")
	if locked is int:
		_heading_locked = locked != 0
		_locked_detour = state.get("heading_needle") == 1
	var index: int = history.current_index() + 1
	heading_changed.emit(index, departure_choice(), 0)


# What a joiner is told beyond the sky: the island, the riders waiting and the raft lying there.
func _join_extras() -> Dictionary:
	var waiting: Array[int] = []
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player.left_island and not player.meters.dead:
			waiting.append(peer_id)
	var raft := session.get_node_or_null(NodePath(RAFT_NAME))
	var integrity: float = 0.0
	if raft != null and raft.get(&"integrity") is float:
		integrity = raft.get(&"integrity")
	return {
		"island": history.current_id(), "island_index": history.current_index(),
		"island_hash": StringName(IslandSource.hash_of(island.layout)), "waiting": waiting, "raft": integrity,
		"history": history_text(),
		"islands": islands_reached, "headings": headings_text(), "heading_locked": 1 if _heading_locked else 0,
		"heading_needle": 1 if _heading_locked and _locked_detour else 0,
		"needle_declined": declined_text(),
		"ended": _how_it_ended(),
	}


## lo-que-se-perdio: the islands stood on as the world state carries them, "index|id", oldest first.
## Each island and index goes once, at its latest stay: who asks the history (the previous island,
## the needle, the libreta's route) reads no more than that.
func history_text() -> PackedStringArray:
	var texts := PackedStringArray()
	for i: int in range(history.entries.size() - 1, -1, -1):
		var entry: IslandHistory.Entry = history.entries[i]
		var text: String = "%d|%s" % [entry.index, entry.layout_id]
		if texts.size() < CoopSession.MAX_HISTORY and not texts.has(text):
			texts.append(text)
	texts.reverse()
	return texts


# lo-que-se-perdio, client: the host's history in place of this peer's; an entry that is not an index
# of the journey and an id is dropped. Which island is off the graph is read from its own layout.
func _follow_history(sent: Variant) -> void:
	if not sent is PackedStringArray:
		return
	var stood := IslandHistory.new()
	for text: String in sent:
		var parts: PackedStringArray = text.split("|")
		if parts.size() != 2 or parts[1].is_empty() or not parts[0].is_valid_int():
			continue
		var index: int = parts[0].to_int()
		if index < 1 or index > CoopSession.MAX_ISLAND_INDEX:
			continue
		var layout := GameState.content.get_entry(&"islands", StringName(parts[1])) as IslandLayoutData
		stood.arrive(StringName(parts[1]), index, layout != null and layout.off_graph)
	if not stood.entries.is_empty():
		history = stood


func _how_it_ended() -> Ended:
	if devuelto:
		return Ended.DEVUELTO
	if stayed:
		return Ended.STAYED
	return Ended.OFF_CHAIN if _off_chain else Ended.NO


## seguir-la-aguja: the departures turned away from the needle as the world state carries them: the
## indexes of the islands they leave, lowest first.
func declined_text() -> PackedInt32Array:
	var indexes := PackedInt32Array()
	for from_index: int in needle_declined:
		if needle_declined[from_index]:
			indexes.append(from_index)
	indexes.sort()
	return indexes


## los-rumbos: the party's headings as the world state carries them: one island id per stop, stop 1
## first, empty where none was chosen, as far as the last stop with one.
func headings_text() -> PackedStringArray:
	var ids := PackedStringArray()
	for index: int in headings:
		if index < 1 or index > CoopSession.MAX_ISLAND_INDEX:
			continue
		while ids.size() < index:
			ids.append("")
		ids[index - 1] = String(headings[index])
	return ids


# The sturdiest raft that ended a crossing intact lies on the next island's build site; any other
# vessel is lost (crossing "Beaching by vessel"): only a route whose vessel is a raft kept on
# arrival beaches one, never a board, a car or swimmers.
func _beached_integrity() -> float:
	var best := _beached_result()
	return best.integrity if best != null else 0.0


# The fittings on that raft (island-stop "Fittings ride with the raft"): the host refits the beached
# raft with them, and the raft tells every client.
func _beached_fittings() -> Array[StringName]:
	var best := _beached_result()
	var fitted: Array[StringName] = []
	if best != null:
		fitted.assign(best.fittings)
	return fitted


# fogon-a-bordo: the stove that raft carried (CrossingResult.stove), or empty.
func _beached_stove() -> Dictionary:
	var best := _beached_result()
	return best.stove if best != null else {}


# el-almendron-flotante, host: every tended carrier that ended its crossing whole and beaches on
# arrival (RouteData.beached_on_arrival) is offered on `fresh` (IslandRoutes.grant, which every peer
# and a joiner hear), floating on the shore water nearest the raft site (the solo spawn on an island
# with none), freed and with every care step but its last in; one unit of each item of that last step
# is laid on the island. Nothing when the island already offers the route (its own car stands) or
# refuses it (the journey's last island), or when the carrier sank, was carried past the island, or
# the landing is a capture's.
func _beach_carriers(fresh: SandbarIsland) -> void:
	var routes := session.get_node_or_null(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	if routes == null or fresh.built == null:
		return
	var done: Dictionary[StringName, bool] = {}
	for result: CrossingResult in _results:
		var route := GameState.content.get_entry(&"routes", result.route_id) as RouteData
		if route == null or not route.beached_on_arrival or done.has(route.id) or route.care_steps.is_empty():
			continue
		if not _came_whole(result, route):
			continue
		var near: Vector2i = fresh.built.raft_site if fresh.built.raft_site.x >= 0 else fresh.built.solo_spawn
		if not routes.grant(route.id, &"", near):
			continue
		done[route.id] = true
		var last: CareStepData = route.care_steps.back()
		routes.share_care(route.id, true, route.care_units() - maxi(last.count, 0), false)
		for item_id: StringName in last.item_ids.slice(0, 1):
			RouteFinds.lay_one(session, fresh.built, fresh.layout, fresh.journey_index, item_id, maxi(last.count, 1))


# Whether the vessel of `result` was a raft.
static func _is_raft(result: CrossingResult) -> bool:
	var route := GameState.content.get_entry(&"routes", result.route_id) as RouteData
	return route != null and route.vessel == DataEnums.Vessel.RAFT


# The sturdiest intact raft's result that came ashore, or null.
func _beached_result() -> CrossingResult:
	var best: CrossingResult = null
	for result: CrossingResult in _results:
		var route := GameState.content.get_entry(&"routes", result.route_id) as RouteData
		if route == null or route.vessel != DataEnums.Vessel.RAFT or not route.vessel_kept_on_arrival:
			continue
		# tarp-sail, gulf-stream: a raft carried past the island is lost to the current, never beached.
		if CrossingDrift.result_overshot(result, route):
			continue
		# lo-pesao-no-estorba: the cutter keeps the raft it rams, sound or not, and all that rode on her.
		if result.caught:
			continue
		if not result.broken and result.integrity > (best.integrity if best != null else 0.0):
			best = result
	return best


# Every player's arrival scatter: their crossing's route's, the default for anyone else.
func _scatter_by_peer() -> Dictionary[int, Vector2i]:
	var scatter: Dictionary[int, Vector2i] = {}
	# la-misma-suerte: by seats, which is the order they are placed in.
	for player: PlayerBody in session.bodies_by_seat():
		scatter[session.peer_of(player)] = ArrivalScatter.DEFAULT_TILES
	for result: CrossingResult in _results:
		var route := GameState.content.get_entry(&"routes", result.route_id) as RouteData
		if route == null:
			continue
		for peer_id: int in result.riders:
			if scatter.has(peer_id):
				scatter[peer_id] = route.arrival_scatter_tiles
	return scatter


# The dead keep their landing cell but anchor nobody's scatter, so a lone survivor's board is not
# scattered away from a body.
func _dead_peers() -> Array[int]:
	var dead: Array[int] = []
	for peer_id: int in session.peer_ids():
		if session.body(peer_id).meters.dead:
			dead.append(peer_id)
	return dead


# The scatter's roll: the run's seed, how far the party has come and the island it lands on (an
# off-graph island such as the secret cay does not count as reached), so a run lands the same way.
func _landing_seed(to_id: StringName) -> int:
	var run_seed: Variant = session.world_state.get("run_seed", 0)
	return hash([run_seed if run_seed is int else 0, islands_reached, String(to_id)])


func _on_changed() -> void:
	check()


# Every peer: the party has landed. Once.
func _mark_landed() -> void:
	if landed:
		return
	landed = true
	journey_landed.emit()


func _on_removal_recorded(_peer_id: int, _player_name: String) -> void:
	_on_changed()


# Host: a drop may leave a dropped body as all that keeps riders waiting (its hold is cut now).
func _on_player_disconnected(_peer_id: int) -> void:
	_on_changed()


func _on_player_spawned(peer_id: int, spawned: PlayerBody) -> void:
	_watch(spawned)
	if _waiting_peers.has(peer_id):
		IslandArrival.hold(spawned)


# coop-reconnect: a rejoined player's body reaches the joiner under its new peer, after the world
# state that names it as waiting.
# lo-que-ya-llevaba, every peer: the crossings that ended name them under the new peer too, so who
# sailed with them, and how far from the raft they wash up, are still read from their own crossing.
func _on_player_rebound(old_peer: int, new_peer: int, rebound: PlayerBody) -> void:
	for result: CrossingResult in _results + landed_results:
		PeerBook.move(result.riders, old_peer, new_peer)
	if _waiting_peers.has(new_peer):
		IslandArrival.hold(rebound)


func _watch(player: PlayerBody) -> void:
	if player != null and not player.meters.died.is_connected(_on_changed):
		player.meters.died.connect(_on_changed)


func _hold_waiting() -> void:
	for peer_id: int in _waiting_peers:
		var player := session.body(peer_id)
		if player != null:
			IslandArrival.hold(player)


# Deferred from check(): the state may have moved on since. The flag stays up while it runs, so a
# check() here never queues it again: a refused landing waits for the next change instead of
# re-queuing itself within the same deferred flush, forever (dropped-teammate-state D5).
func _travel_when_idle() -> void:
	if is_inside_tree() and check() == Outcome.TRAVEL:
		if _waits_for_the_dark():
			get_tree().process_frame.connect(_travel_when_idle, CONNECT_ONE_SHOT)
			return
		travel(next_id())
	_due_ms = 0
	_travel_queued = false


## Host (a-oscuras-se-carga): the party that has crossed and waits for the dark lands now: the game is closing, and
## the crossing it finished counts. Nothing when no landing waits.
func land_now() -> void:
	if _due_ms > 0 and check() == Outcome.TRAVEL:
		travel(next_id())
	_due_ms = 0


# a-oscuras-se-carga: never longer than DARK_MS, whatever becomes of the fade.
func _waits_for_the_dark() -> bool:
	if not is_dimming.is_valid():
		return false
	if _due_ms == 0:
		_due_ms = Time.get_ticks_msec()
	return Time.get_ticks_msec() - _due_ms < DARK_MS and is_dimming.call()


# Every peer, from the host's travel_to: the old level goes, the next one is built and the players
# land on it. A chain's island is generated here from the run seed (and a handmade one dressed,
# los-parajes); when its hash is not the host's `island_hash`, the client warns, asks the host for
# its text once and lands when it arrives (island-generator design §6). A host that keeps the
# handmade island as drawn (empty hash) is followed as drawn.
func _load(layout_id: StringName, arrivals: Dictionary, raft_integrity: float, index: int = 0, island_hash: String = "") -> void:
	if session.multiplayer.is_server() and not resolve(layout_id, index if index > 0 else _next_index(layout_id)).is_empty():
		landing_due.emit(_landing(layout_id, arrivals, raft_integrity, index))
	# los-restos: only the load `travel` started takes its salvage; any other load finds none.
	var salvage: Dictionary[StringName, int] = _salvage
	_salvage = {}
	if index <= 0:
		index = _next_index(layout_id)
	var resolved: Dictionary = resolve(layout_id, index)
	var next_layout: IslandLayoutData = resolved.get("layout")
	if next_layout == null:
		return
	if resolved["island_hash"] != island_hash:
		if island_hash.is_empty() and not resolved["chain"]:
			# el-caserio: as drawn, but the variant the run draws for the visit (the host's own draw).
			next_layout = ChainVariants.drawn_layout(GameState.content.get_entry(&"islands", layout_id) as IslandLayoutData, index, run_seed())
		else:
			next_layout = _received.get(island_hash)
			if next_layout == null:
				_ask_for(layout_id, arrivals, raft_integrity, index, island_hash, String(resolved["island_hash"]))
				return
	_pending.clear()
	var with_creatures: bool = island.with_creatures
	_clear_level()
	var fresh := (load(ISLAND_SCENE_PATH) as PackedScene).instantiate() as SandbarIsland
	fresh.layout = next_layout
	fresh.with_creatures = with_creatures
	fresh.journey_index = index
	session.get_parent().add_child(fresh)
	# en-su-propia-fila: before the session, as the first island is, so whoever stands on a place's very row is
	# drawn before its picture and not under it.
	session.get_parent().move_child(fresh, session.get_index())
	island = fresh
	# los-rumbos: the new island's heading is free until a crossing leaves it.
	_heading_locked = false
	session.terrain = fresh.terrain
	session.spawn_points = fresh.spawn_points(false)
	_land(arrivals)
	# seguir-sin-perder: a raft that came ashore whole, with neither raft nor salvage left of it, is one
	# going on with a run that has been lost since: what it brought still lies by the site.
	var lost_since: bool = raft_integrity <= 0.0 and salvage.is_empty() and _beached_result() != null
	if session.multiplayer.is_server() and raft_integrity <= 0.0 and salvage.is_empty() and not lost_since:
		HeavyLoads.lose_cargo(session)
	fresh.furnish(session)
	fresh.beach_raft(raft_integrity)
	if session.multiplayer.is_server() and _capture_landing:
		# el-acta: the boats that made the capture are in port with the acta.
		var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
		if spawner != null:
			spawner.hold_patrol()
	if session.multiplayer.is_server():
		# el-cajon: taken whether or not a raft came ashore, so nothing lost waits for a later one.
		var cargo: Array[InventorySlot] = _take_cargo()
		var before: Array[Node] = session.pickups.get_children()
		if raft_integrity > 0.0:
			fresh.refit_raft(_beached_fittings())
			fresh.restock_raft(cargo)
			# fogon-a-bordo: the stove and its pot as the crossing left them.
			fresh.restove_raft(_beached_stove())
			# la-soga-que-quedaba: what mends a raft too loose to launch, where the island has none.
			fresh.lay_loose_raft_kit(raft_integrity)
		elif not salvage.is_empty():
			# los-restos: the raft came ashore and the landing took it apart: what was left of it on
			# the site, its cajón's load round it, and every peer told.
			fresh.salvage_raft(salvage, cargo)
			# la-soga-del-banco: the bar has no rope to finish it with, so its kit tops the salvage up.
			fresh.lay_raftless_kit()
			session.tell_raft_salvaged()
		elif lost_since:
			fresh.salvage_raft({}, cargo)
			fresh.lay_raftless_kit()
		else:
			# las-noventa-millas: a landing with no raft at all (a swim, a carrier, a release) finds the
			# chain's raftless kit on the site: on the final bar, someone else's raft.
			fresh.lay_raftless_kit()
		brought_pickups.clear()
		for node: Node in session.pickups.get_children():
			if not before.has(node):
				brought_pickups[node.get_instance_id()] = true
		fresh.place_pickups(session)
		if not _capture_landing:
			# el-almendron-flotante: the car that brought the party lies off the landing.
			_beach_carriers(fresh)
	landed_results = _results.duplicate()
	came_in_pieces = (raft_integrity <= 0.0 and _beached_result() != null and not lost_since) or _results.any(func(each: CrossingResult) -> bool:
		return each.broken and _is_raft(each))
	_results.clear()
	# The host's message names the island's index (0 from an older caller: the next index). An
	# off-graph layout (the secret cay) is never an island reached (endings-progression), and the
	# islands reached are the highest index, so a restart counts nothing twice.
	history.arrive(layout_id, index, next_layout.off_graph)
	islands_reached = maxi(islands_reached, history.reached())
	_mark_sunk(spent_carrier())
	island_loaded.emit(fresh)
	var back: Array[int] = []
	for peer_id: int in arrivals:
		if arrivals[peer_id].get("back", false) == true and session.body(peer_id) != null:
			back.append(peer_id)
	if not back.is_empty():
		session.friends_back.emit(back)
	prepare_next()


# la-pausa-larga: how the party lands on `layout_id`, as plain values.
func _landing(layout_id: StringName, arrivals: Dictionary, raft: float, index: int) -> Dictionary:
	var best := _beached_result()
	var heavy: Dictionary = session.get_meta(HeavyLoads.CARGO_META, {})
	return {
		"to": layout_id, "index": index if index > 0 else _next_index(layout_id), "arrivals": arrivals.duplicate(true),
		"raft": raft, "salvage": _salvage.duplicate(), "capture": _capture_landing,
		"results": RunSnapshot.list_out(_results, RunSnapshot.RESULT),
		"cargo": RunSnapshot.stacks_out(cargo_of(best.route_id)) if best != null else ([] as Array[Dictionary]),
		"heavy": heavy.get("items", [] as Array[StringName]).duplicate(),
	}


## Host (la-pausa-larga): a run gone on with lands as `landing` (from `landing_due`) says, the players with
## the health and energy they have now.
func land_again(landing: Dictionary) -> void:
	_results = RunSnapshot.results_in(landing["results"])
	_salvage.assign(landing["salvage"])
	_capture_landing = landing["capture"]
	var best := _beached_result()
	if best != null:
		stow_cargo(best.route_id, RunSnapshot.stacks_in(landing["cargo"]))
	var arrivals: Dictionary = landing["arrivals"].duplicate(true)
	for peer_id: int in arrivals:
		var player := session.body(peer_id)
		if player != null:
			arrivals[peer_id]["health"] = player.meters.health
			arrivals[peer_id]["energy"] = player.meters.energy
		# el-que-vuelve: they came back the first time the party landed here.
		arrivals[peer_id].erase("back")
	# el-rumbo-puesto: the heavy finds beside the raft ride in again (a run kept before has none).
	var heavy: Array = landing.get("heavy", [])
	if not heavy.is_empty():
		session.set_meta(HeavyLoads.CARGO_META, {"items": heavy.duplicate()})
	var to: StringName = landing["to"]
	var index: int = landing["index"]
	# seguir-juntos: only here: whoever else comes in hears of the island as they do.
	session.travel_to(String(to), index, resolve(to, index).get("island_hash", ""), arrivals, landing["raft"])
	_capture_landing = false


# Client: the island built here differs from the host's; warn, keep the travel and ask once.
func _ask_for(island_id: StringName, arrivals: Dictionary, raft: float, index: int, island_hash: String, ours: String) -> void:
	if session.multiplayer.is_server():
		push_error("island-generator: the host's own %s %d does not match its hash" % [island_id, index])
		return
	var asked: bool = not _pending.is_empty() and _pending["island_hash"] == island_hash
	_pending = {"island_id": island_id, "arrivals": arrivals, "raft": raft, "index": index, "island_hash": island_hash}
	if asked:
		return
	push_warning("island-generator: %s %d built here as %s, the host's is %s; asking the host for it" % [island_id, index, ours, island_hash])
	session.request_island.rpc_id(CoopSession.HOST_ID, String(island_id), index)


# Host: a client asked for the text of `island_id` number `index`; it gets the host's island (a
# chain's or a dressed handmade one's, los-parajes; a layout as drawn has none to send).
func _on_island_text_requested(peer_id: int, island_id: StringName, index: int) -> void:
	var text: String = IslandSource.text_of(resolve(island_id, index))
	if not text.is_empty():
		session.receive_island.rpc_id(peer_id, text)


# Client: the host's text. It parses with its size limit, must hash to the host's hash, and then the
# waiting travel lands on it.
func _on_island_text_received(text: String) -> void:
	if _pending.is_empty():
		return
	var island_hash: String = _pending["island_hash"]
	if text.sha256_text() != island_hash:
		push_warning("island-generator: the host's island text does not match its hash; ignored")
		return
	var layout := IslandSource.layout_from_text(text, GameState.content)
	if layout == null:
		push_warning("island-generator: the host's island text does not read; ignored")
		return
	# cada-cayo-su-nombre: the text does not carry the reef's name, which every peer knows from the run seed.
	IslandShapes.name_island(layout, GameState.content.get_entry(&"chains", _pending["island_id"]) as ChainData, run_seed(), _pending["index"])
	_received[island_hash] = layout
	var waiting: Dictionary = _pending
	_load(waiting["island_id"], waiting["arrivals"], waiting["raft"], waiting["index"], island_hash)


# Frees the old island and everything it put in the session (its workbench, routes, build site,
# raft, spots, signs and creature spawner). The host also frees the pick-ups and creatures: the
# spawners take them off every client.
func _clear_level() -> void:
	var routes := session.get_node_or_null(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	if routes != null:
		routes.closing = true
	island.get_parent().remove_child(island)
	island.queue_free()
	for child: Node in session.get_children():
		if child == self or SESSION_NODES.has(child.name):
			continue
		session.remove_child(child)
		child.queue_free()
	if session.multiplayer.is_server():
		for node: Node in session.pickups.get_children():
			node.queue_free()
		for node: Node in session.entities.get_children():
			node.queue_free()
		Cangrejos.of(session).leave_loads()


# Everyone's ground and camera, then the arrivals on the cells the host sent (a cell that is not
# land on this island falls back to the landing cells in peer order), with the health and energy
# the host sent (the host's own meters already have them).
func _land(arrivals: Dictionary) -> void:
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		player.terrain = island.terrain
		IslandArrival.fit_camera(player, island.bounds)
	var peers: Array[int] = []
	for peer_id: Variant in arrivals:
		peers.append(peer_id)
	var positions: Dictionary[int, Vector2] = IslandArrival.landing_positions(island.built, peers)
	var is_host: bool = session.multiplayer.is_server()
	for peer_id: int in peers:
		var player := session.body(peer_id)
		if player == null:
			continue
		var at: Vector2 = positions[peer_id]
		var cell: Variant = (arrivals[peer_id] as Dictionary).get("cell")
		if cell is Vector2i and _is_land(cell):
			at = IslandLayout.cell_center(cell)
		if arrivals[peer_id].get("back", false) == true:
			ComeBack.stand(player)
		IslandArrival.land(player, at, island.terrain)
		if is_host and not player.meters.dead:
			player.meters.health = arrivals[peer_id]["health"]
			player.meters.energy = arrivals[peer_id]["energy"]


# A cell of the island a player can stand on: walkable ground, not water.
func _is_land(cell: Vector2i) -> bool:
	var ground: Variant = island.built.terrain.cells.get(cell)
	return ground != null and IslandLayout.WALKABLE.has(ground) and ground != DataEnums.Terrain.SHALLOWS
