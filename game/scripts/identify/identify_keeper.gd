class_name IdentifyKeeper
extends Node
## fruta-roja (crafting-inventory "Every peer knows what the party knows", "What names a plant"):
## the session's keeper of the identify game. A child named IdentifyKeeper of every CoopSession
## (never an autoload: it ends with its session), made when the session is ready, on every peer.
## Every peer draws the run's looks from the run seed it holds (PlantLooks.draw on the world state's
## seed: the same SHA-256 dice everywhere), again whenever that seed changes. The host keeps the
## plants the party knows, names a plant when something names it (`identify`: a finished use, a touch
## that lands, a sale, an IDENTIFY_ITEM effect, a profile's carry) and checks sight every `check_s`:
## a player whose background carries IDENTIFIES_UNKNOWN_PLANTS, or is listed in a plant's
## `identified_on_sight_by`, or who stands by a companion who identifies plants (alfredo), names the
## plants in their own bag, on the ground within `sight_tiles` and in another living player's bag
## within `show_tiles`. Each change sends the known list to every client whose player is in the
## session; a joiner gets it on arrival when it is not empty. A client's copy is for drawing only: it
## never names a plant and drops anything that is not the host's or names an item that is no unknown
## plant. The same with exactly one player offline (the local peer is the host). A test steps the
## sight check by hand (`step`).

## A plant was named for the party, on every peer. `said`: it is news (the notice row says it);
## false for what a profile brought at the start.
signal identified(item_id: StringName, said: bool)
## The looks or the known list changed (a new draw, a client's message included).
signal state_changed

const NODE_NAME: StringName = &"IdentifyKeeper"
const HOST_ID: int = 1
const TILE: float = 16.0
const ITEMS: StringName = &"items"
const BACKGROUNDS: StringName = &"backgrounds"
## A message's lists are cut to this many (there are nine plants).
const MAX_ENTRIES: int = 64

var session: CoopSession = null
var tuning: IdentifyTuning = IdentifyTuning.standard()
## A test's run seed for the draw (-1: the session's world state).
var seed_override: int = -1
## plant id -> look id: this peer's draw from the run seed.
var looks: Dictionary[StringName, StringName] = {}
## The plants the party knows, in the order learned.
var known: Array[StringName] = []

var _drawn: bool = false
# The run seed the looks were drawn from.
var _drawn_seed: int = 0
var _check_left_s: float = 0.0


## The keeper of `of_session`, made on first ask (the session asks when it is ready, so it exists on
## every peer under the same name before any message). Null without a session.
static func of(of_session: CoopSession) -> IdentifyKeeper:
	if of_session == null or not is_instance_valid(of_session):
		return null
	var keeper := of_session.get_node_or_null(NodePath(NODE_NAME)) as IdentifyKeeper
	if keeper == null:
		keeper = IdentifyKeeper.new()
		keeper.name = NODE_NAME
		keeper.session = of_session
		of_session.add_child(keeper)
	return keeper


## The keeper of the session `at` is under, or null (never made here): a node under no session
## reads every item as itself.
static func find(at: Node) -> IdentifyKeeper:
	if at == null or not is_instance_valid(at):
		return null
	var found := at as CoopSession
	if found == null:
		found = CoopSession.of(at)
	if found == null:
		return null
	return found.get_node_or_null(NodePath(NODE_NAME)) as IdentifyKeeper


## Host: names `item_id` for the party of `at`'s session. False for anything else.
static func name_for(at: Node, item_id: StringName, said: bool = true) -> bool:
	var keeper := find(at)
	return keeper != null and keeper.identify(item_id, said)


func _ready() -> void:
	if session == null:
		session = get_parent() as CoopSession
	if session != null:
		session.join_state_sent.connect(_on_join_state_sent)
	draw_looks()


func _physics_process(delta: float) -> void:
	if session == null:
		return
	# Every peer draws again when the run seed it holds changes (a client's world state arriving, a
	# test or the island playground setting it late): the looks are always the seed's.
	if not _drawn or _drawn_seed != run_seed():
		draw_looks(true)
	if is_host():
		step(delta)


func is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


## Whether the party knows `item_id` (an id that is no unknown plant is always known).
func knows(item_id: StringName) -> bool:
	return known.has(item_id) or not PlantLooks.is_plant(_item(item_id))


## The look `item_id` shows this run: the drawn one, or before any draw the first look of its group
## that no plant keeps for itself. Null for a non-plant.
func look_of(item_id: StringName) -> PlantLook:
	var item := _item(item_id)
	if not PlantLooks.is_plant(item) or tuning == null:
		return null
	var drawn: PlantLook = tuning.look(looks.get(item_id, &""))
	if drawn != null:
		return drawn
	for candidate: PlantLook in tuning.looks_of(item.identify_group):
		if not _fixed_looks().has(candidate.id):
			return candidate
	return null


## Draws the run's looks from the run seed this peer holds (once; again with `force`). Nothing is
## sent: every peer draws the same looks from the same seed.
func draw_looks(force: bool = false) -> void:
	if _drawn and not force:
		return
	_drawn = true
	_drawn_seed = run_seed()
	looks = PlantLooks.draw(_drawn_seed, GameState.content, tuning)
	state_changed.emit()


## The seed this peer draws from: a test's, else the session's world state (0 when unset; a client
## holds the host's).
func run_seed() -> int:
	if seed_override >= 0:
		return seed_override
	var value: Variant = session.world_state.get("run_seed", 0) if session != null else 0
	return value if value is int else 0


## Host: the party learns `item_id`. `said`: the notice row says it on every peer (false for a
## profile's carry). False, changing nothing, on a client, for an item that is no unknown plant or
## for one already known.
func identify(item_id: StringName, said: bool = true) -> bool:
	if not is_host() or known.has(item_id) or not PlantLooks.is_plant(_item(item_id)):
		return false
	known.append(item_id)
	_send(item_id if said else &"")
	identified.emit(item_id, said)
	state_changed.emit()
	return true


## Host: names every id of `ids` that is an unknown plant, silently (a profile's carry). Returns how
## many were new.
func bring(ids: PackedStringArray) -> int:
	var added: int = 0
	for id: String in ids.slice(0, maxi(tuning.max_carried, 0) if tuning != null else 0):
		if id.length() <= GameSettings.MAX_BACKGROUND_LENGTH and identify(StringName(id), false):
			added += 1
	return added


## The known list as a profile keeps it.
func known_list() -> PackedStringArray:
	var out := PackedStringArray()
	for id: StringName in known:
		out.append(String(id))
	return out


# --- the host's sight check ---------------------------------------------------------------------

## Host: advances the sight check by `delta`; every `check_s` it runs once.
func step(delta: float) -> void:
	_check_left_s -= delta
	if _check_left_s > 0.0:
		return
	_check_left_s = tuning.check_s if tuning != null else 0.5
	check_sight()


## Host: what every living player with a right to see names now (see the class notes).
func check_sight() -> void:
	if not is_host() or session == null or tuning == null:
		return
	var bodies: Array[PlayerBody] = _living()
	for seer: PlayerBody in bodies:
		var rights: Dictionary = _rights(seer)
		if rights.is_empty():
			continue
		for id: StringName in _bag_plants(seer):
			_see(id, rights)
		for other: PlayerBody in bodies:
			if other != seer and other.global_position.distance_to(seer.global_position) <= tuning.show_tiles * TILE:
				for id: StringName in _bag_plants(other):
					_see(id, rights)
		var reach: float = tuning.sight_tiles * TILE
		for node: Node in session.pickups.get_children():
			var lying := node as WorldItem
			if lying != null and not lying.is_queued_for_deletion() and lying.global_position.distance_to(seer.global_position) <= reach:
				_see(lying.item_id, rights)


# What `seer` may name by sight: {"all": true} for every plant (the perk, Alfredo's company), else
# plant id -> true for each plant listing their background; empty for nothing.
func _rights(seer: PlayerBody) -> Dictionary:
	var background := GameState.content.get_entry(BACKGROUNDS, seer.background_id) as BackgroundData if GameState.content != null and not seer.background_id.is_empty() else null
	if background != null and background.perks.has(DataEnums.Perk.IDENTIFIES_UNKNOWN_PLANTS):
		return {"all": true}
	if CompanionSkill.identifies_at(seer):
		return {"all": true}
	var listed: Dictionary = {}
	if seer.background_id.is_empty():
		return listed
	for item: ItemData in PlantLooks.plants():
		if item.identified_on_sight_by.has(seer.background_id):
			listed[item.id] = true
	return listed


func _see(id: StringName, rights: Dictionary) -> void:
	if known.has(id) or (not rights.has("all") and not rights.has(id)):
		return
	identify(id, true)


func _bag_plants(body: PlayerBody) -> Array[StringName]:
	var found: Array[StringName] = []
	if body == null or body.inventory == null:
		return found
	for slot: InventorySlot in body.inventory.slots:
		if not slot.is_empty() and not found.has(slot.item_id) and PlantLooks.is_plant(_item(slot.item_id)):
			found.append(slot.item_id)
	return found


func _living() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player != null and not player.meters.dead and not player.left_island:
			found.append(player)
	return found


# --- messages -----------------------------------------------------------------------------------

# The known list, to every client whose player is in this session (a peer still in another run, as
# at a rematch, has no keeper at this path yet: it gets the list when it joins, from join_state_sent).
func _send(said_id: StringName) -> void:
	if not is_host() or session == null or multiplayer.get_peers().is_empty():
		return
	var ids: PackedStringArray = known_list()
	var connected: PackedInt32Array = multiplayer.get_peers()
	for peer_id: int in session.peer_ids():
		if peer_id != multiplayer.get_unique_id() and connected.has(peer_id):
			receive_state.rpc_id(peer_id, ids, String(said_id))


# A joiner: what the party knows, when it knows anything (the looks it draws itself).
func _on_join_state_sent(peer_id: int) -> void:
	if is_host() and not known.is_empty():
		receive_state.rpc_id(peer_id, known_list(), "")


## Clients, from the host: the known list and the plant just named ("" for none). Anything not from
## the host, too long, or naming an item that is no unknown plant is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_state(known_ids: PackedStringArray, said_id: String) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or known_ids.size() > MAX_ENTRIES:
		return
	var new_known: Array[StringName] = []
	for id: String in known_ids:
		if not PlantLooks.is_plant(_item(StringName(id))):
			return
		if not new_known.has(StringName(id)):
			new_known.append(StringName(id))
	var before: Array[StringName] = known.duplicate()
	known = new_known
	for id: StringName in known:
		if not before.has(id):
			identified.emit(id, String(id) == said_id)
	state_changed.emit()


func _item(id: StringName) -> ItemData:
	if id.is_empty() or GameState.content == null:
		return null
	return GameState.content.get_entry(ITEMS, id) as ItemData


func _fixed_looks() -> Dictionary[StringName, bool]:
	var fixed: Dictionary[StringName, bool] = {}
	for item: ItemData in PlantLooks.plants():
		if not item.fixed_unknown_look.is_empty():
			fixed[item.fixed_unknown_look] = true
	return fixed
