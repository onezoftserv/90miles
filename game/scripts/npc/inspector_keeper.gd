class_name InspectorKeeper
extends NpcRole
## el-inspector (npcs-dialogue "The fisheries inspector", "Contraband in sight", "The bribe",
## "Watched lines"): a standing NPC with an InspectorData file turns up on some runs (one roll
## from the run seed) and, while he stands there, what his file names is contraband.
## - Host, each physics tick: a living, visible player within his sight who carries contraband
##   is stopped (he calls it). Some seconds later he inspects them: the contraband they carry,
##   and any lying loose near him or them, is taken, and a fine with it (units of the cheapest
##   thing they carry that cover it). A stopped player who gets far from him first has run: the
##   patrol is brought sooner by the informer role's own call and he signals with a noise the
##   patrol's own rule hears, until he is bribed or the day ends.
## - Not carrying it is the way round: left on the ground out of his reach, in the chest, eaten,
##   or carried past him hidden. He sees nobody who is hidden or under water.
## - The bribe: a player who has met him holds out an item of value whose units cover it and
##   pays with the hold. That buys the party the rest of the day: no stops, no signals.
## - While he watches (there and not bribed), the NPC his file names says its `watched_` states
##   in the place of its own (`reword`); what its favour takes and pays does not change.
## - Every peer: his calls show over him and his state (`set_state`) words the prompt.
## Solo is the same: one player can hide it, bribe him, pay the fine or run.

## Every peer: inspector `npc_id`'s state changed.
signal state_changed(npc_id: StringName)
## Host: inspector `npc_id` took `units` of contraband from a player.
signal seized(npc_id: StringName, units: int)
## Host: a stopped player ran from inspector `npc_id`.
signal ran(npc_id: StringName)

const NODE_NAME: StringName = &"Inspector"
## His dialogue states.
const GREET: StringName = &"greet"
## la-gente-distingue: to a player he meets on a day the party has already paid for.
const GREET_BRIBED: StringName = &"greet_bribed"
const DEMAND: StringName = &"demand"
const BRIBED: StringName = &"bribed"
const CHAT_BRIBED: StringName = &"chat_bribed"
const CALL_HALT: StringName = &"call_halt"
const CALL_SEIZE: StringName = &"call_seize"
const CALL_NO_FINE: StringName = &"call_no_fine"
const CALL_CLEAN: StringName = &"call_clean"
const CALL_RAN: StringName = &"call_ran"
const BRIBE_PROMPT: StringName = &"bribe_prompt"
const NOISE_SOURCE: StringName = &"inspector"
## Run flags: he fined somebody; somebody ran and he called the patrol; he was bribed.
const FINED_FLAG: StringName = &"inspector_fined"
const CALLED_FLAG: StringName = &"inspector_called"
const BRIBED_FLAG: StringName = &"inspector_bribed"

## Host: totals of the run (a test reads them).
var seized_units: int = 0
var fined_units: int = 0
var hurried: int = 0
var signals: int = 0
# Host: inspector id -> his book.
var _books: Dictionary[StringName, Book] = {}
# Every peer: inspector id -> bribed today / called the patrol, as the host said.
var _bribed: Dictionary[StringName, bool] = {}
var _called: Dictionary[StringName, bool] = {}


## Host: one inspector's day.
class Book extends RefCounted:
	var day: int = 0
	var bribed: bool = false
	var called: bool = false
	var signal_s: float = 0.0
	## Peer id -> seconds until that stopped player is inspected.
	var stops: Dictionary[int, float] = {}
	## Peer id -> seconds he leaves that player alone.
	var calm: Dictionary[int, float] = {}


func node_name() -> StringName:
	return NODE_NAME


func _ready() -> void:
	if keeper != null and session() != null:
		session().player_rebound.connect(_on_player_rebound)


# lo-que-ya-llevaba: a player he has just inspected is left alone for the rest of that time, even if
# their connection drops and they come back.
func _on_player_rebound(old_peer: int, new_peer: int, _rebound: PlayerBody) -> void:
	for id: StringName in _books:
		PeerBook.move(_books[id].calm, old_peer, new_peer)


func inspector_of(id: StringName) -> InspectorData:
	return InspectorData.of(id)


## Host: the book of inspector `id` (made on first use).
func book_of(id: StringName) -> Book:
	if not _books.has(id):
		_books[id] = Book.new()
	return _books[id]


## Whether inspector `id` was bribed today / has called the patrol, as this peer knows it.
func bribed(id: StringName) -> bool:
	return _bribed.get(id, false)


func called(id: StringName) -> bool:
	return _called.get(id, false)


## Host: whether the player of `peer_id` is stopped by inspector `id` now.
func stopped(id: StringName, peer_id: int) -> bool:
	return _books.has(id) and _books[id].stops.has(peer_id)


## How many units of `item` pay inspector `id`'s bribe; 0 when the item is worth nothing.
func bribe_units(id: StringName, item: ItemData) -> int:
	var data := inspector_of(id)
	if data == null or item == null or data.contraband_ids.has(item.id):
		return 0
	return TradeRules.units_for(data.bribe_value, TradeValues.standard().value_of(item))


## Whether `player` can bribe inspector `id` now: an item of value in hand, enough units of it.
func can_bribe(id: StringName, player: PlayerBody) -> bool:
	var held := NpcRole.held_item(player)
	var units: int = bribe_units(id, held)
	return units > 0 and player.inventory.count_id(held.id) >= units


## Host: whether NPC `npc_id`'s lines are the watched ones now: an inspector whose file names it
## stands on this island and is not bribed.
func watching(npc_id: StringName) -> bool:
	return not _watcher_of(npc_id).is_empty()


func is_gone(id: StringName, _index: int) -> bool:
	var data := inspector_of(id)
	return data != null and not data.turns_up(keeper.travel.run_seed(), id)


func island_ready() -> void:
	for id: StringName in _books:
		_books[id].stops.clear()
		_books[id].calm.clear()


func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)


## Host: one step of every inspector standing on the island the party is on.
func step(delta: float) -> void:
	var clock: DayClock = sky().clock
	for id: StringName in keeper.cells_placed():
		var data := inspector_of(id)
		var body := keeper.body_of(id)
		if data == null or body == null:
			continue
		var book := book_of(id)
		if book.day != clock.day:
			var had: bool = book.bribed or book.called
			book.day = clock.day
			book.bribed = false
			book.called = false
			if had:
				_tell(id)
		for peer_id: int in book.calm.keys():
			book.calm[peer_id] -= delta
			if book.calm[peer_id] <= 0.0:
				book.calm.erase(peer_id)
		if book.bribed:
			book.stops.clear()
			continue
		if book.called:
			book.signal_s -= delta
			if book.signal_s <= 0.0:
				book.signal_s = maxf(data.signal_every_s, 0.1)
				signals += 1
				session().events.make_noise(body.global_position, data.signal_noise_tiles, NOISE_SOURCE)
		for player: PlayerBody in NpcSight.seen(session(), body.global_position, data.sight_tiles(clock.phase())):
			var peer_id: int = session().peer_of(player)
			if book.stops.has(peer_id) or book.calm.has(peer_id) or player.downed:
				continue
			if InspectorRules.carried(player.inventory, data.contraband_ids) > 0:
				book.stops[peer_id] = data.halt_s
				_call(id, CALL_HALT, 0)
		for peer_id: int in book.stops.keys():
			var player := session().body(peer_id)
			if not NpcRole.can_act(player) or session().is_dropped(peer_id):
				# Down, dead or gone: he has nobody to inspect.
				book.stops.erase(peer_id)
				continue
			if player.global_position.distance_to(body.global_position) > data.run_tiles * IslandLayout.TILE:
				book.stops.erase(peer_id)
				_run(id, book)
				continue
			book.stops[peer_id] -= delta
			if book.stops[peer_id] <= 0.0:
				book.stops.erase(peer_id)
				_inspect(id, data, book, player, peer_id)


func npc_placed(id: StringName, _index: int, _cell: Vector2i) -> void:
	if inspector_of(id) != null:
		_tell(id)


func tell_joiner(peer_id: int) -> void:
	for id: StringName in _books:
		set_state.rpc_id(peer_id, String(id), _books[id].bribed, _books[id].called)


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	var data := inspector_of(id)
	if data == null:
		return {}
	var key: int = player.get_instance_id()
	var book := book_of(id)
	var first: bool = npc_talk.mark_met(key)
	var state: StringName = DEMAND
	if first:
		# la-gente-distingue: whoever comes after a friend settled is not asked for it again.
		state = GREET_BRIBED if book.bribed else GREET
	elif book.bribed:
		state = CHAT_BRIBED
	elif can_bribe(id, player):
		var held := NpcRole.held_item(player)
		player.inventory.take_from_hand(ToolVerbs.held_slot(player), bribe_units(id, held))
		book.bribed = true
		book.called = false
		book.stops.clear()
		book.day = sky().clock.day
		session().run_record.set_flag(BRIBED_FLAG)
		_tell(id)
		state = BRIBED
	return {"lines": npc_talk.state_lines(state, key, player), "first": first, "paid": false}


func prompt(id: StringName, by: PlayerBody, npc_talk: NpcTalk, locale: String, met: bool) -> String:
	if inspector_of(id) == null or not met or bribed(id) or not is_instance_valid(by) or not can_bribe(id, by):
		return ""
	return npc_talk.form_text(BRIBE_PROMPT, locale)


func reword(id: StringName, lines: Array[StringName], player: PlayerBody, npc_talk: NpcTalk) -> Array[StringName]:
	var watcher: StringName = _watcher_of(id)
	if watcher.is_empty() or npc_talk.dialogue == null:
		return lines
	var prefix: String = inspector_of(watcher).watched_prefix
	var key: int = player.get_instance_id()
	var said: Array[StringName] = []
	var swapped: Dictionary[StringName, bool] = {}
	for line_id: StringName in lines:
		var state: StringName = _state_of(npc_talk, line_id)
		if swapped.has(state):
			continue
		var watched: Array[StringName] = npc_talk.state_lines(StringName(prefix + String(state)), key, player) if not state.is_empty() else ([] as Array[StringName])
		if watched.is_empty():
			said.append(line_id)
		else:
			swapped[state] = true
			said.append_array(watched)
	return said


## la-gente-distingue, every peer: the state of NPC `npc_id`'s own that `state` words anew under an inspector's eye
## (`reword`), or `state` itself.
func unwatched(npc_id: StringName, state: StringName) -> StringName:
	for id: StringName in keeper.talks:
		var data := inspector_of(id)
		if data != null and data.watched_npc_id == npc_id:
			return StringName(String(state).trim_prefix(data.watched_prefix))
	return state


## Every peer, from the host: inspector `npc_id` is bribed for the day, or has called the patrol.
@rpc("authority", "call_local", "reliable")
func set_state(npc_id: String, is_bribed: bool, has_called: bool) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or inspector_of(id) == null:
		return
	_bribed[id] = is_bribed
	_called[id] = has_called
	state_changed.emit(id)


# Host: the inspection of `player`: contraband carried and lying loose nearby is taken, then
# the fine. Nothing found, nothing owed.
func _inspect(id: StringName, data: InspectorData, book: Book, player: PlayerBody, peer_id: int) -> void:
	var body := keeper.body_of(id)
	var taken: int = 0
	for item_id: StringName in data.contraband_ids:
		var units: int = player.inventory.count_id(item_id)
		if units > 0 and player.inventory.remove_id(item_id, units):
			taken += units
	var reach: float = data.seize_tiles * IslandLayout.TILE
	for child: Node in _loose_items():
		var loose := child as WorldItem
		# Still in its trap (a harvest hold): not loose, and not his to take from Ramón.
		if loose == null or loose.is_queued_for_deletion() or loose.harvest_hold_s > 0.0 or not data.contraband_ids.has(loose.item_id):
			continue
		if loose.global_position.distance_to(body.global_position) <= reach or loose.global_position.distance_to(player.global_position) <= reach:
			taken += loose.count
			loose.queue_free()
	book.calm[peer_id] = data.calm_s
	if taken == 0:
		_call(id, CALL_CLEAN, 0)
		return
	seized_units += taken
	seized.emit(id, taken)
	var fine: Dictionary = InspectorRules.fine_of(player.inventory, TradeValues.standard(), data.fine_value, data.contraband_ids, data.fine_last_categories)
	if fine.is_empty():
		_call(id, CALL_NO_FINE, 0)
		return
	player.inventory.remove_id(fine["id"], fine["units"])
	fined_units += fine["units"]
	session().run_record.set_flag(FINED_FLAG)
	_call(id, CALL_SEIZE, 0)


# Host: the pick-ups lying on the island (the session's pick-up spawner puts them under Pickups).
func _loose_items() -> Array[Node]:
	var pickups: Node = session().pickups
	return pickups.get_children() if pickups != null else ([] as Array[Node])


# Host: a stopped player ran: the patrol is told by the informer's own call, and he signals.
func _run(id: StringName, book: Book) -> void:
	_call(id, CALL_RAN, 0)
	ran.emit(id)
	if book.called:
		return
	book.called = true
	book.signal_s = 0.0
	session().run_record.set_flag(CALLED_FLAG)
	hurried += keeper.informers.hurry_patrol()
	_tell(id)


func _tell(id: StringName) -> void:
	if is_host():
		var book := book_of(id)
		set_state.rpc(String(id), book.bribed, book.called)


func _call(id: StringName, state_name: StringName, index: int) -> void:
	keeper.call_out.rpc(String(id), String(state_name), index)


# Host: the inspector standing on this island, not bribed, whose file names `npc_id`; or &"".
func _watcher_of(npc_id: StringName) -> StringName:
	for id: StringName in keeper.cells_placed():
		var data := inspector_of(id)
		if data != null and data.watched_npc_id == npc_id and not book_of(id).bribed:
			return id
	return &""


# The dialogue state that holds line `line_id`, or &"".
static func _state_of(npc_talk: NpcTalk, line_id: StringName) -> StringName:
	for state: DialogueStateData in npc_talk.dialogue.states:
		if state == null:
			continue
		for line: DialogueLineData in state.lines:
			if line != null and line.id == line_id:
				return state.state
	return &""
