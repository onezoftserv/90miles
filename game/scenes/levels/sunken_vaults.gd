class_name SunkenVaults
extends Node2D
## los-yates (island-generation "Three yachts of six", "El Tigre circles the yachts"; coop-networking
## "The yachts on every peer"): the keeper of an island's sunken vaults (the yacht graveyard's six
## yachts: the standing POIs whose data names a SunkenVaultData). A session child under one name on
## every peer, gone with the island's other furniture.
## - Host: a dive (MovementStep.Move.DIVE, a crouch in the water) that spends the vault's `dive_s` within
##   its reach forces the hatch. What it holds goes into the diver's bag, and what does not fit floats
##   up where they dive. When the party has opened `picks` of them, any players' dives together, the
##   sand slides over the rest (BURIED) and nobody opens those. A lone player makes all three dives.
## - Every peer: each hull drawn as it stands (SunkenVaultLook), the counts told on the notice, and once
##   a stay this peer's player reads how it is done and what each shut yacht shows from outside.
## - Host: the island's El Tigre is given the hulls as her beat (Creature.beat), in order round their
##   middle, so she circles the yachts and not the whole key.
## A joiner hears the states with the join state, told as no news. Solo has no client: nothing is sent.
##
## Borrowed (design.md "Reference games"): Brogue CE's item libraries (every prize in sight, one taken
## and the other cages close), with dives in place of altars and three picks in place of one.

## Every peer: vault `poi_id` was opened, with `left` more the party may open.
signal vault_opened(poi_id: StringName, left: int)
## Every peer: the last pick was made and the rest are buried.
signal rest_buried()

enum State { SHUT, OPENED, BURIED }

const NAME: StringName = &"SunkenVaults"
const LOOK_PREFIX: String = "Yate_"
const HOST_ID: int = CoopSession.HOST_ID
const TILE: float = 16.0
## A player this near a shut hull (tiles) reads what it shows. The painter lays one yacht 6 cells off the
## land, which is 8.5 tiles at the most slanted, so there is always one to read from the shore.
const PEEK_TILES: float = 9.0
## Seconds between two notes this keeper shows, so one is read before the next covers it.
const NOTE_GAP_S: float = 4.5
## una-cosa-por-otra: the same after the first one, how a yacht is opened: three sentences, told once a stay.
const HOW_GAP_S: float = 12.0
## HUD lines (HudText.lines).
const HOW_LINE: StringName = &"yates_como"
const OPENED_LINE: StringName = &"yates_abierto"
const OPENED_LAST_LINE: StringName = &"yates_abierto_ultimo"
const BURIED_LINE: StringName = &"yates_tapados"

var words: HudText = HudText.load_default()
## The vaults, in the order of their POI ids (the same on every peer), and each one's POI and cell.
var ids: Array[StringName] = []
var pois: Array[PoiData] = []
var cells: Array[Vector2i] = []
## Each vault's State, in `ids`' order: the host's, which every client hears.
var states: PackedInt32Array = PackedInt32Array()
## How many the party may open (the first vault's `picks`).
var picks: int = 0
## Host: El Tigre as posted here, or null.
var guard: Creature = null
## What this peer's player has read (tests): HOW_LINE and the ids whose peek was shown, in order.
var told: Array[StringName] = []
## The last note shown on this peer ("" before the first), for tests.
var last_line: String = ""
## Host: messages sent to clients.
var sent_count: int = 0

var _session: CoopSession = null
# Host: per body (instance id), the vault its dive is at and the seconds spent there, and whether this
# dive has already opened one.
var _at: Dictionary[int, int] = {}
var _spent_s: Dictionary[int, float] = {}
var _done: Dictionary[int, bool] = {}
var _note_wait_s: float = 0.0


func _init() -> void:
	name = NAME
	y_sort_enabled = true


## Every peer: the keeper of `built`'s sunken vaults in `session`, or null on an island with none. The
## host posts El Tigre through `spawner` (none without one) once the spawner has begun.
static func furnish(session: CoopSession, built: IslandLayout, spawner: CreatureSpawner = null, catalog: ContentCatalog = null) -> SunkenVaults:
	if session == null or built == null:
		return null
	var keeper := SunkenVaults.new()
	keeper.read(built, catalog if catalog != null else GameState.content)
	if keeper.ids.is_empty():
		keeper.free()
		return null
	session.add_child(keeper)
	keeper.setup(session)
	if spawner != null:
		# After the spawner's own start (deferred too), when it is known whether this peer is the host.
		keeper.post_guard.call_deferred(spawner)
	return keeper


## The sunken vaults of `session`'s island, or null.
static func of(session: CoopSession) -> SunkenVaults:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as SunkenVaults


## Reads `built`'s standing POIs that name a sunken vault, in the order of their ids, all shut.
func read(built: IslandLayout, content: ContentCatalog) -> void:
	var names: Array[String] = []
	for poi_id: StringName in built.poi_cells:
		names.append(String(poi_id))
	names.sort()
	for id: String in names:
		var poi := content.get_entry(&"pois", StringName(id)) as PoiData if content.has_entry(&"pois", StringName(id)) else null
		if poi == null or poi.sunken_vault == null:
			continue
		ids.append(poi.id)
		pois.append(poi)
		cells.append(built.poi_cells[StringName(id)])
		states.append(State.SHUT)
	picks = maxi(pois[0].sunken_vault.picks, 0) if not pois.is_empty() else 0


## Every peer: follows `session` (null in unit tests: then it is the host and sends nothing) and draws
## the hulls.
func setup(session: CoopSession) -> void:
	_session = session
	for k: int in ids.size():
		var look := SunkenVaultLook.new()
		look.name = LOOK_PREFIX + String(ids[k])
		look.position = spot(k)
		add_child(look)
		look.bind(self, k)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	step(delta)
	if _session == null or not _is_host() or left() <= 0:
		return
	var bodies: Array[PlayerBody] = []
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if body != null:
			bodies.append(body)
	watch(bodies, delta)


## Where vault `index` lies, in the session's coordinates.
func spot(index: int) -> Vector2:
	return IslandLayout.cell_center(cells[index])


## How many more the party may open.
func left() -> int:
	return maxi(0, picks - opened_count())


func opened_count() -> int:
	return states.count(State.OPENED)


## The shut vault whose hatch `position` is in reach of, or -1.
func in_reach(position: Vector2) -> int:
	var best: int = -1
	var best_d: float = INF
	for k: int in ids.size():
		if states[k] != State.SHUT:
			continue
		var d: float = position.distance_to(spot(k))
		if d <= pois[k].sunken_vault.reach_tiles * TILE and d < best_d:
			best = k
			best_d = d
	return best


## Host: `delta` seconds of `bodies`: each diving at a shut hatch works at it, and forces it when the
## vault's `dive_s` is up; a dive opens one at most. A body that is not diving (or is dead), or that
## swims off to another hull, starts from nothing.
func watch(bodies: Array[PlayerBody], delta: float) -> void:
	for body: PlayerBody in bodies:
		if body == null or not is_instance_valid(body):
			continue
		var key: int = body.get_instance_id()
		if body.meters.dead or body.movement_state != MovementStep.Move.DIVE:
			_forget(key)
			_done.erase(key)
			continue
		if _done.has(key):
			continue
		var index: int = in_reach(body.global_position)
		if index < 0:
			_forget(key)
			continue
		if _at.get(key, -1) != index:
			_at[key] = index
			_spent_s[key] = 0.0
		_spent_s[key] += delta
		if _spent_s[key] + 0.000001 >= pois[index].sunken_vault.dive_s:
			_forget(key)
			_done[key] = true
			_open(index, body)
			if left() <= 0:
				return


## Seconds `body`'s dive has worked at a hatch so far (tests).
func spent_s(body: PlayerBody) -> float:
	return float(_spent_s.get(body.get_instance_id(), 0.0))


func _forget(key: int) -> void:
	_at.erase(key)
	_spent_s.erase(key)


# Host: vault `index` is open: what it holds is `by`'s, the last pick buries the rest, and every peer
# hears it.
func _open(index: int, by: PlayerBody) -> void:
	var next: PackedInt32Array = states.duplicate()
	next[index] = State.OPENED
	if next.count(State.OPENED) >= picks:
		for k: int in next.size():
			if next[k] == State.SHUT:
				next[k] = State.BURIED
	_hand_over(pois[index].sunken_vault, by)
	_apply(next, true)
	if _session == null or not is_inside_tree():
		return
	for peer: int in _peers_in_run():
		receive_states.rpc_id(peer, states)
		sent_count += 1


# Host: each row into the diver's bag; what does not fit floats up where they dive.
func _hand_over(vault: SunkenVaultData, by: PlayerBody) -> void:
	for row: SpawnEntryData in vault.contents:
		if row == null or row.kind != SpawnEntryData.Kind.ITEM or row.count.x <= 0:
			continue
		var over: int = row.count.x - by.inventory.add(row.ref_id, row.count.x)
		if over > 0 and _session != null and is_inside_tree():
			_session.spawn_pickup(row.ref_id, over, by.position)


# Every peer: the vaults stand as `next`; with `news`, what changed is told.
func _apply(next: PackedInt32Array, news: bool) -> void:
	var before: PackedInt32Array = states
	states = next.duplicate()
	if not news:
		return
	for k: int in ids.size():
		if before[k] != State.OPENED and states[k] == State.OPENED:
			_tell_opened(k)
			vault_opened.emit(ids[k], left())
	if not before.has(State.BURIED) and states.has(State.BURIED):
		rest_buried.emit()


## The line for vault `index` just opened, in `locale`: how many are left to open, or that the sand has
## the rest.
func opened_line(index: int, locale: String) -> String:
	var stern: String = pois[index].sunken_vault.stern(locale)
	if states.has(State.BURIED):
		return words.line(BURIED_LINE, locale) % stern
	if left() == 1:
		return words.line(OPENED_LAST_LINE, locale) % stern
	return words.line(OPENED_LINE, locale) % [stern, left()]


func _tell_opened(index: int) -> void:
	_show(opened_line(index, "es"), opened_line(index, "en"))


## `delta` seconds on this peer: its player reads, once a stay each, how a yacht is opened (at the first
## one in sight) and then what each shut one near them shows, one note at a time.
func step(delta: float) -> void:
	_note_wait_s = maxf(0.0, _note_wait_s - delta)
	if _note_wait_s > 0.0 or left() <= 0:
		return
	var own: PlayerBody = _own_body()
	if own == null or not DroneKeeper.on_the_island(own):
		return
	var index: int = _next_peek(own.position)
	if index < 0:
		return
	if not told.has(HOW_LINE):
		told.append(HOW_LINE)
		_show(words.line(HOW_LINE, "es"), words.line(HOW_LINE, "en"))
		_note_wait_s = HOW_GAP_S
		return
	told.append(ids[index])
	_show(pois[index].sunken_vault.peek_es, pois[index].sunken_vault.peek_en)


# The nearest shut vault within PEEK_TILES of `position` whose peek this peer has not shown, or -1.
func _next_peek(position: Vector2) -> int:
	var best: int = -1
	var best_d: float = PEEK_TILES * TILE
	for k: int in ids.size():
		if states[k] != State.SHUT or told.has(ids[k]):
			continue
		var d: float = position.distance_to(spot(k))
		if d <= best_d:
			best = k
			best_d = d
	return best


func _show(es: String, en: String) -> void:
	_note_wait_s = NOTE_GAP_S
	last_line = Habla.both(es, en, CoopSession.locale_of(_session))
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, es, en)


## The middle of the hulls, in the session's coordinates.
func middle() -> Vector2:
	var total := Vector2.ZERO
	for k: int in ids.size():
		total += spot(k)
	return total / maxf(1.0, float(ids.size()))


## The hulls' places in order round their middle: El Tigre's beat.
func beat() -> PackedVector2Array:
	var centre: Vector2 = middle()
	var stops: Array[Vector2] = []
	for k: int in ids.size():
		stops.append(spot(k))
	stops.sort_custom(func(a: Vector2, b: Vector2) -> bool: return (a - centre).angle() < (b - centre).angle())
	return PackedVector2Array(stops)


## Host: the island's El Tigre, spawned by her own rule, takes the hulls as her beat (Creature.beat).
## Nothing on a client, without a spawner or on an island she is not on.
func post_guard(spawner: CreatureSpawner) -> void:
	if not is_instance_valid(spawner) or not _is_host() or (_session != null and not is_inside_tree()):
		return
	for creature: Creature in spawner.creatures():
		if creature.data != null and creature.data.behavior == CreatureData.Behavior.TIGER_HUNT:
			creature.beat = beat()
			guard = creature
			return


## Clients: the host's vaults stand as `next`, and what changed is news.
@rpc("authority", "call_remote", "reliable")
func receive_states(next: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or next.size() != ids.size():
		return
	_apply(next, true)


## Clients: a joiner's vaults, as they stand, told as no news.
@rpc("authority", "call_remote", "reliable")
func receive_join(next: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or next.size() != ids.size():
		return
	_apply(next, false)


# Host: a joiner or a rejoined player hears the states, after the world state that loads its island.
func _send_to(peer: int) -> void:
	if _is_host() and is_inside_tree() and multiplayer.get_peers().has(peer):
		receive_join.rpc_id(peer, states)
		sent_count += 1


# Connected clients with a player in the session (a peer still joining hears it when admitted).
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers


# This peer's own player, or null (no session, out of the tree).
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	return _session.body(_session.multiplayer.get_unique_id())


func _is_host() -> bool:
	return not is_inside_tree() or multiplayer.is_server()
