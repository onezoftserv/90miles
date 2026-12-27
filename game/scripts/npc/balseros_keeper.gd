class_name BalserosKeeper
extends NpcRole
## los-otros-balseros (npcs-dialogue "The other balseros' camp", "The other balseros compete", "Robbing
## the other balseros"): a standing NPC with a BalserosData file is a group of other balseros. The one
## who talks is the NPC itself (NpcTalk's favour, TradeKeeper's trade); this role stands the rest.
## - Host: the group camps where its set piece's dice say (SetPieceSites.rolled), always on the variants
##   its file names, never on the last island. Its mates and its pile go on free cells round the talker
##   and every peer is told (`set_camp`); a joiner is told on arrival.
## - Host, by day: one mate at a time walks to the nearest coconut on a palm or thing the island laid,
##   takes one unit if it is still there with no player beside it, and brings it to the pile (the
##   group's trade stock). Each leg is one message (`walk`); the peers walk the mate themselves.
## - Host: a completed hold on the pile robs the group: its goods to the robber, Ánimo off every living
##   player on the island, and the run flag they remember it by. From then on they trade nothing, ask
##   nothing and say so, and a later island shows no pile.
## - con-algo-en-la-mano: nobody walks off from a player beside them (the talk goes on there), and a joiner is told
##   of the trip under way, so who is out does not stand at home on their screen.
## - Every peer: the pile shows the trade's stock, so nothing more is sent for it.
## - la-balsa-del-motor: a group may have its raft beside it, broken until its favour is done, not trade,
##   and argue: its people call its lines out in turn while a player is near (`bicker`).
## - con-quien-hablas: like whoever talks, the mates and the pile go where a player sees them and has nothing
##   else to use beside them, while the camp has such a place.
## - los-de-la-duna: where a hurricane comes, the camp stands above its sea, they call the storm out
##   instead of their hail, and no mate walks out while it blows.
## - gente-con-memoria: once their favour is done they hail a friend, not a stranger (`call_friends`), and
##   whoever talks to them first is not hailed after it. Their hail is read before they go on arguing; while a
##   patrol's squad is out on the island they do not argue: a line as it lands and another once it is gone.
## - la-ultima-lectura: an argument comes in rounds, the entries of its dialogue state: an answer follows its question
##   as soon as that one can have been read, a round's last word is followed by a rest (`argue_rest_s`), and nobody is
##   shouted at in the middle of a talk.
## Solo is the same: one player trades, helps or robs, and nothing is sent.

## Every peer: group `npc_id` stands with its mates and its pile.
signal camp_set(npc_id: StringName)
## Host: a mate of group `npc_id` brought one `item_id` to the pile.
signal brought(npc_id: StringName, item_id: StringName)
## Host: the player of `peer_id` robbed group `npc_id`.
signal robbed(npc_id: StringName, peer_id: int)

const NODE_NAME: StringName = &"Balseros"
## Their dialogue states.
const ROBBED_TALK: StringName = &"robbed_talk"
const CALL_HAIL: StringName = &"call_hail"
const CALL_STORM: StringName = &"call_storm"
const CALL_THIEVES: StringName = &"call_thieves"
const CALL_ROBBED: StringName = &"call_robbed"
## gente-con-memoria: their hail once the favour is done, and what an arguing group says as a squad lands and
## once it is gone. A group with no such lines hails as ever and goes quiet without a word.
const CALL_FRIENDS: StringName = &"call_friends"
const CALL_SQUAD: StringName = &"call_squad"
const CALL_SQUAD_GONE: StringName = &"call_squad_gone"
const ROBBED_NOTICE: StringName = &"robbed_notice"
const NO_CELL: Vector2i = Vector2i(-1, -1)
## The mates and the pile stand at least this far from each other and from the talker, in tiles.
const APART_TILES: float = 1.5
## The pile keeps this far from what else a hand reaches for by the landing (the bench, the raft site,
## the arrow post), in tiles, where the camp has room.
const PILE_CLEAR_TILES: float = 2.5
## The ground they camp on, where the camp has room.
const SAND: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE]
## la-ultima-lectura: no question of an argument was asked twice yet.
const NONE_RETOLD: int = -1
## Sanity bounds on a host message.
const MAX_MATES: int = 6
## No mate can set out: a player is beside each.
const NOBODY: int = -1
## la-balsa-de-verdad: the ground their beached raft's picture lies on, in tiles round its middle; where the camp
## has no such place, a row less.
const RAFT_TILES: Vector2i = Vector2i(5, 3)
## The rows in front of it where a palm would hang its crown over the raft.
const CROWN_ROWS: int = 4
const MAX_PATH: int = 512
const MAX_PX: float = 65536.0

## This peer: the notice said when a group was robbed.
var last_notice: String = ""
## This peer: the id of the last line of an argument it heard.
var last_argued: StringName = &""
# Host: NPC id -> its camp on the island the host is on.
var _camps: Dictionary[StringName, Camp] = {}
# Every peer: NPC id -> {index, looks, spots, pile}, as the host said, and the "walk" that came before its people.
var _told: Dictionary[StringName, Dictionary] = {}
# Host: the walking grid of the island the camps are on.
var _grid: AStarGrid2D = null
var _hud: RunHud = null


## Host: one group's stay on one island.
class Camp extends RefCounted:
	var index: int = 0
	var looks: Array[StringName] = []
	var spots: PackedVector2Array = PackedVector2Array()
	var pile: Vector2 = Vector2.ZERO
	## Where its raft lies: one place, or none.
	var raft: PackedVector2Array = PackedVector2Array()
	var argue_s: float = 0.0
	var argued: int = 0
	## lo-que-acaba-de-pasar: seconds since the last line of it.
	var argue_ago_s: float = 0.0
	## la-ultima-lectura: the question it went back to last, which is not asked a third time.
	var retold: int = NONE_RETOLD
	var hailed: bool = false
	## gente-con-memoria: a squad is out on the island and the players near were told so.
	var hushed: bool = false
	## Item id -> units taken this stay.
	var taken: Dictionary[StringName, int] = {}
	var wait_s: float = 0.0
	var trip: Trip = null


## Host: one mate's way out and back.
class Trip extends RefCounted:
	var mate: int = 0
	var item_id: StringName = &""
	## The palm or the pick-up it goes to.
	var target: Variant = null
	var path: PackedVector2Array = PackedVector2Array()
	var leg_s: float = 0.0
	var left_s: float = 0.0
	var back: bool = false
	var got: bool = false


func node_name() -> StringName:
	return NODE_NAME


func _ready() -> void:
	keeper.placed.connect(_show)
	keeper.trade.state_changed.connect(_show_pile)
	keeper.quest_changed.connect(func(id: StringName, _done: bool) -> void: _show_raft(id))


func balseros_of(id: StringName) -> BalserosData:
	return BalserosData.of(id)


func open(hud: RunHud) -> void:
	_hud = hud


## Host: group `id`'s camp on this island, or null.
func camp_of(id: StringName) -> Camp:
	return _camps.get(id, null)


## Whether the party robbed group `id` this run (the run's flags reach every peer).
func was_robbed(id: StringName) -> bool:
	var data := balseros_of(id)
	return data != null and not data.robbed_flag.is_empty() and session().run_record.has_flag(data.robbed_flag)


## Whether group `data` camps on island `index` of the run `run_seed`, `variant` its island's variant.
static func camps(data: BalserosData, run_seed: int, index: int, variant: StringName) -> bool:
	if Journey.is_last(index):
		return false
	var piece := GameState.content.get_entry(SetPieceSites.SET_PIECES, data.piece_id) as SetPieceData
	if piece == null:
		return false
	if not variant.is_empty() and data.always_variants.has(variant) and run_seed != 0 and SetPieceSites.allows(piece.id):
		return true
	return SetPieceSites.rolled(piece, run_seed, index)


func is_gone(id: StringName, index: int) -> bool:
	var data := balseros_of(id)
	if data == null:
		return false
	var island: SandbarIsland = keeper.travel.island
	var variant: StringName = ChainVariants.variant_id(island.layout) if is_instance_valid(island) else &""
	return not camps(data, keeper.travel.run_seed(), index, variant)


func closes_trade(id: StringName) -> bool:
	var data := balseros_of(id)
	return data != null and (not data.trades or was_robbed(id))


# Host: a favour of group `id` is done: what they paid with was the pile.
func favour_done(id: StringName) -> void:
	var data := balseros_of(id)
	if is_host() and data != null and data.favour_empties:
		keeper.trade.sell_out(id)


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	# gente-con-memoria: whoever talks to them has found them: no hail follows.
	var camp := camp_of(id)
	if camp != null:
		camp.hailed = true
	if not was_robbed(id):
		return {}
	var key: int = player.get_instance_id()
	var first: bool = npc_talk.mark_met(key)
	return {"lines": npc_talk.state_lines(ROBBED_TALK, key), "first": first, "paid": false}


func prompt(id: StringName, _by: PlayerBody, npc_talk: NpcTalk, locale: String, _met: bool) -> String:
	# Robbed, they take no favour from anyone: the plain talk's words, whatever the player holds.
	return npc_talk.form_text(NpcTalk.PROMPT, locale) if was_robbed(id) else ""


# --- the camp --------------------------------------------------------------------------------------

func island_ready() -> void:
	if not is_host():
		return
	var index: int = keeper.travel.history.current_index()
	_camps.clear()
	_grid = null
	for id: StringName in keeper.cells_placed():
		var data := balseros_of(id)
		if data == null:
			continue
		var camp := _pitch(id, data, index)
		_camps[id] = camp
		set_camp.rpc(String(id), index, _packed(camp.looks), camp.spots, camp.pile, camp.raft)


func tell_joiner(peer_id: int) -> void:
	for id: StringName in _camps:
		var camp := _camps[id]
		set_camp.rpc_id(peer_id, String(id), camp.index, _packed(camp.looks), camp.spots, camp.pile, camp.raft)
		var figure := mate_of(id, camp.trip.mate) if camp.trip != null else null
		if figure != null:
			var way: PackedVector2Array = PackedVector2Array()
			for point: Vector2 in figure.way_left():
				way.append(point + keeper.body_of(id).position)
			walk.rpc_id(peer_id, String(id), camp.trip.mate, way, String(camp.trip.item_id) if camp.trip.got else "")


# Host: the mates' and the pile's places round the talker: free dry cells within the camp's reach, the
# nearest first, each apart from the others. con-quien-hablas: those a palm hides, or right beside what else a
# hand reaches for, come after the rest. A mate with no place is not there.
func _pitch(id: StringName, data: BalserosData, index: int) -> Camp:
	var camp := Camp.new()
	camp.index = index
	camp.wait_s = data.gather_every_s
	var centre: Vector2 = keeper.body_of(id).position
	camp.pile = centre
	var built: IslandLayout = keeper.travel.island.built
	var spots: Array[Vector2] = []
	var laid: Array[Vector2i] = keeper.locks.cells_stood() + keeper.consignas.cells_stood() + keeper.pages_here()
	var shun: Dictionary[Vector2i, NpcPlacement.InView] = NpcPlacement.shunned(built, keeper.things_here() + laid)
	for cell: Vector2i in NpcPlacement.free_cells(built, keeper.cells_taken() + keeper.sea_takes() + keeper.finds_take() + keeper.ways_take() + laid):
		var spot: Vector2 = IslandLayout.cell_center(cell)
		if spot.distance_to(centre) <= data.camp_tiles * IslandLayout.TILE:
			spots.append(spot)
	# The sand first, then the nearest.
	var on_sand := func(spot: Vector2) -> bool: return SAND.has(built.terrain.terrain_at(CreatureNav.cell_of(spot)))
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		if on_sand.call(a) != on_sand.call(b):
			return on_sand.call(a)
		return a.distance_squared_to(centre) < b.distance_squared_to(centre))
	var used: Array[Vector2] = [centre]
	# Another group's camp on this island keeps its places.
	for other: Camp in _camps.values():
		used.append_array(Array(other.spots))
		used.append(other.pile)
	if data.with_raft:
		var place: Variant = _raft_place(spots, used, built.palms)
		if place != null:
			camp.raft.append(place)
			# Nobody stands on it.
			used.append_array(_under_raft(place, RAFT_TILES.y))
	var busy: Array[Vector2i] = [built.workbench, built.raft_site, RumboKeeper.cell_on(keeper.travel)]
	var free_of_all := func(spot: Vector2) -> bool:
		return not busy.any(func(cell: Vector2i) -> bool: return cell != NO_CELL and IslandLayout.cell_center(cell).distance_to(spot) < PILE_CLEAR_TILES * IslandLayout.TILE)
	# con-quien-hablas: the nearest place apart from the rest that is no poorer to stand on than `worst`.
	var place_for := func(worst: NpcPlacement.InView, clear: bool) -> int:
		return spots.find_custom(func(spot: Vector2) -> bool:
			return shun.get(CreatureNav.cell_of(spot), NpcPlacement.InView.CLEAR) <= worst and _apart(spot, used) and (not clear or free_of_all.call(spot)))
	for clear: bool in [true, false]:
		var at: int = _first_place(place_for, clear)
		if at >= 0:
			camp.pile = spots[at]
			used.append(camp.pile)
			break
	for look: StringName in data.mates(keeper.travel.run_seed(), id):
		var at: int = _first_place(place_for, false)
		if at < 0:
			break
		camp.looks.append(look)
		camp.spots.append(spots[at])
		used.append(spots[at])
	return camp


# con-quien-hablas: `place_for`'s answer for a place in plain sight with nothing beside it, else for one in plain
# sight, else for any; -1 with none.
static func _first_place(place_for: Callable, clear: bool) -> int:
	for worst: NpcPlacement.InView in [NpcPlacement.InView.CLEAR, NpcPlacement.InView.CROWDED, NpcPlacement.InView.HIDDEN]:
		var at: int = place_for.call(worst, clear)
		if at >= 0:
			return at
	return -1


# Where a raft lies among the `free` places: whole on them and under no palm's crown, or under one, or with a row
# less, moved up so its foot stays out of the water. Null when the camp has no room for one.
static func _raft_place(free: Array[Vector2], used: Array[Vector2], palms: Array[Vector2i]) -> Variant:
	var whole: Array[Vector2] = free.filter(func(spot: Vector2) -> bool: return _room_for_raft(spot, free, used, RAFT_TILES.y))
	for spot: Vector2 in whole:
		if not _under_a_palm(spot, palms):
			return spot
	if not whole.is_empty():
		return whole[0]
	for spot: Vector2 in free:
		if _room_for_raft(spot, free, used, RAFT_TILES.y - 1):
			return spot + Vector2.UP * IslandLayout.TILE
	return null


# Whether a palm stands so near in front of a raft centred on `spot` that its crown hides it.
static func _under_a_palm(spot: Vector2, palms: Array[Vector2i]) -> bool:
	var cell: Vector2i = CreatureNav.cell_of(spot)
	for y: int in range(1, CROWN_ROWS + 1):
		for x: int in range(-RAFT_TILES.x / 2 - 1, RAFT_TILES.x / 2 + 2):
			if palms.has(cell + Vector2i(x, y)):
				return true
	return false


# Whether a raft centred on `spot` lies on free ground, on nobody, in the first `deep` of its rows.
static func _room_for_raft(spot: Vector2, free: Array[Vector2], used: Array[Vector2], deep: int) -> bool:
	return _under_raft(spot, deep).all(func(part: Vector2) -> bool: return free.has(part) and _apart(part, used))


# The middles of the cells a raft centred on `spot` lies on, from the row behind it, `deep` rows.
static func _under_raft(spot: Vector2, deep: int) -> Array[Vector2]:
	var parts: Array[Vector2] = []
	for y: int in deep:
		for x: int in RAFT_TILES.x:
			parts.append(spot + Vector2(x - RAFT_TILES.x / 2, y - 1) * IslandLayout.TILE)
	return parts


static func _apart(spot: Vector2, used: Array[Vector2]) -> bool:
	return not used.any(func(other: Vector2) -> bool: return other.distance_to(spot) < APART_TILES * IslandLayout.TILE)


## Every peer, from the host: group `npc_id` on island `index`: its mates' looks and places and its
## pile's place (session coordinates).
@rpc("authority", "call_local", "reliable")
func set_camp(npc_id: String, index: int, looks: PackedStringArray, spots: PackedVector2Array, pile: Vector2, raft: PackedVector2Array) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or balseros_of(id) == null or looks.size() != spots.size() or looks.size() > MAX_MATES:
		return
	if not _valid(pile) or not _all_valid(spots) or raft.size() > 1 or not _all_valid(raft):
		return
	for look: String in looks:
		if not balseros_of(id).mate_looks.has(StringName(look)):
			return
	_told[id] = {"index": index, "looks": looks, "spots": spots, "pile": pile, "raft": raft}
	_show(id)


# This peer: the mates and the pile stand with the talker's figure, once, when the host's word is about
# the island this peer is on. They are the figure's children, so they go with it.
func _show(id: StringName) -> void:
	var body := keeper.body_of(id)
	if body == null or not _told.has(id) or body.has_node(NodePath(BalserosPile.NAME)):
		return
	var camp: Dictionary = _told[id]
	if camp["index"] != keeper.travel.history.current_index():
		return
	# Sorted with the players one by one, not as one figure.
	body.y_sort_enabled = true
	var looks: PackedStringArray = camp["looks"]
	var spots: PackedVector2Array = camp["spots"]
	for at: int in looks.size():
		var mate := BalseroMate.new()
		mate.setup(StringName(looks[at]), at, spots[at] - body.position)
		body.add_child(mate)
	var pile := BalserosPile.new()
	pile.position = (camp["pile"] as Vector2) - body.position
	pile.hold_time_s = balseros_of(id).rob_hold_s
	pile.interacted.connect(_on_robbed.bind(id))
	body.add_child(pile)
	_show_pile(id)
	for spot: Vector2 in camp["raft"] as PackedVector2Array:
		var raft := BalserosRaft.new()
		raft.position = spot - body.position
		body.add_child(raft)
	_show_raft(id)
	if camp.has("walk"):
		var under_way: Array = camp["walk"]
		camp.erase("walk")
		_walk(id, under_way[0], under_way[1], under_way[2], true)
	camp_set.emit(id)


## This peer: group `id`'s pile, or null.
func pile_of(id: StringName) -> BalserosPile:
	var body := keeper.body_of(id)
	return body.get_node_or_null(NodePath(BalserosPile.NAME)) as BalserosPile if body != null else null


## This peer: mate `at` of group `id`, or null.
func mate_of(id: StringName, at: int) -> BalseroMate:
	var body := keeper.body_of(id)
	return body.get_node_or_null(NodePath(BalseroMate.NAME_FORMAT % at)) as BalseroMate if body != null else null


## This peer: group `id`'s beached raft, or null.
func raft_of(id: StringName) -> BalserosRaft:
	var body := keeper.body_of(id)
	return body.get_node_or_null(NodePath(BalserosRaft.NAME)) as BalserosRaft if body != null else null


func _show_raft(id: StringName) -> void:
	var raft := raft_of(id)
	if raft != null:
		raft.show_fixed(keeper.talk_of(id).quest_done)


func _show_pile(id: StringName) -> void:
	var pile := pile_of(id)
	if pile != null:
		pile.show_goods(keeper.trade.goods_of(id))


# --- competing (host) ------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)


## Host: one step of every group on the island the party is on.
func step(delta: float) -> void:
	var storm := HurricaneKeeper.of(session())
	for id: StringName in _camps:
		var data := balseros_of(id)
		var body := keeper.body_of(id)
		if body == null:
			continue
		var camp := _camps[id]
		if not camp.hailed and _has_ears_near(body, data.sight_tiles):
			camp.hailed = true
			_say(id, camp, _hail(id, storm != null and storm.sea_closed()))
		_step_argument(id, data, camp, body, delta)
		if camp.trip != null:
			_step_trip(id, data, camp, delta)
		elif not camp.looks.is_empty() and not (storm != null and storm.is_blowing()) and data.gather_phases.has(sky().clock.phase()):
			camp.wait_s -= delta
			var mate: int = _next_out(camp, data) if camp.wait_s <= 0.0 else NOBODY
			if mate != NOBODY:
				camp.wait_s = data.gather_every_s
				_set_out(id, data, camp, mate)


# gente-con-memoria: what group `id` shouts to whoever it sees first on an island, `storm` when a hurricane shuts
# the sea: the thieves, then the storm, then the friends who did their favour, else anybody.
func _hail(id: StringName, storm: bool) -> StringName:
	if was_robbed(id):
		return CALL_THIEVES
	if storm:
		return CALL_STORM
	var talk := keeper.talk_of(id)
	return CALL_FRIENDS if talk.quest_done and not talk.ways(CALL_FRIENDS).is_empty() else CALL_HAIL


# Host, gente-con-memoria: group `id` shouts `named`, and argues again no sooner than it can have been read.
func _say(id: StringName, camp: Camp, named: StringName) -> void:
	keeper.call_out.rpc(String(id), String(named), 0)
	camp.argue_s = maxf(camp.argue_s, _read_s(keeper.talk_of(id).ways(named), 0))


# The time to read line `at` of whichever of `ways` takes longest: each peer picks its own words.
static func _read_s(ways: Array[DialogueStateData], at: int) -> float:
	var longest: float = 0.0
	for way: DialogueStateData in ways:
		for text: String in [way.lines[at].text_es, way.lines[at].text_en]:
			longest = maxf(longest, CallWindows.show_s(text))
	return longest


# Host, la-ultima-lectura: whether a player they see within `tiles` can listen. Whoever has a talk open on the host's
# own screen reads that; a friend's screen leaves the argument out by itself (`bicker`).
func _has_ears_near(body: NpcBody, tiles: float) -> bool:
	var busy: PlayerBody = session().body(multiplayer.get_unique_id()) if OwnVoice.in_talk(session()) else null
	return NpcSight.seen(session(), body.global_position, tiles).any(func(player: PlayerBody) -> bool: return player != busy)


## gente-con-memoria: whether a patrol's squad is out on this peer's island: rowing in, ashore or rowing back.
func squad_out() -> bool:
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		var boat := node as Creature
		if boat != null and boat.multiplayer == multiplayer and not boat.is_queued_for_deletion() \
				and boat.data != null and boat.data.patrol != null and boat.squad_state != PatrolRoute.Squad.NONE:
			return true
	return false


# Host: they go on arguing while somebody they see is near, each line the next one's turn. gente-con-memoria: not
# while a squad is out: whoever is near hears one line as it lands and one once it is gone. la-ultima-lectura: nor
# while whoever is near is in a talk.
func _step_argument(id: StringName, data: BalserosData, camp: Camp, body: NpcBody, delta: float) -> void:
	if data.argue_state.is_empty() or was_robbed(id) or keeper.talk_of(id).quest_done:
		return
	camp.argue_s -= delta
	camp.argue_ago_s += delta
	var near: bool = not NpcSight.seen(session(), body.global_position, data.argue_tiles).is_empty()
	if squad_out():
		if near and not camp.hushed:
			camp.hushed = true
			_say(id, camp, CALL_SQUAD)
		return
	if camp.hushed:
		camp.hushed = false
		if near:
			_say(id, camp, CALL_SQUAD_GONE)
			return
	if camp.argue_s > 0.0 or not _has_ears_near(body, data.argue_tiles):
		return
	var ways: Array[DialogueStateData] = keeper.talk_of(id).ways(data.argue_state)
	if ways.is_empty():
		return
	var in_round: int = ways[0].lines.size()
	# lo-que-acaba-de-pasar: whoever comes back a while later did not hear the first half: it starts over there.
	# la-ultima-lectura: once; whoever walks past again hears the next pair, not the same question a third time.
	if _is_answer(camp.argued % in_round) and camp.argue_ago_s > 2.0 * data.argue_every_s:
		var question: int = camp.argued - 1
		if camp.retold == question:
			camp.argued += 1
		else:
			camp.argued = question
			camp.retold = question
	var at: int = camp.argued % in_round
	camp.argue_ago_s = 0.0
	if at == in_round - 1:
		# cuento-completo: with every round told, a good while goes by before the first one again.
		camp.argue_s = data.argue_again_s if (camp.argued + 1) % (in_round * ways.size()) == 0 else data.argue_rest_s
	else:
		# la-ultima-lectura: the answer comes as soon as its question can have been read, so a passer-by gets the joke.
		camp.argue_s = data.argue_every_s if _is_answer(at) else _read_s(ways, at)
	bicker.rpc(String(id), camp.argued)
	camp.argued += 1


# la-ultima-lectura: a round is written in pairs, a line and its answer, and one more to end it.
static func _is_answer(at: int) -> bool:
	return at % 2 == 1


## Every peer, from the host: group `npc_id` calls line `turn` of its argument out, said by whoever's
## turn it is: the talker, then each mate. Once it is over they start another one (a-grito-limpio).
## la-ultima-lectura: a player in a talk reads none of it.
@rpc("authority", "call_local", "reliable")
func bicker(npc_id: String, turn: int) -> void:
	var id := StringName(npc_id)
	var data := balseros_of(id)
	var body := keeper.body_of(id)
	if not _is_from_host() or data == null or body == null or turn < 0 or OwnVoice.in_talk(session()):
		return
	var said := keeper.gritos.line(session(), keeper.talk_of(id), data.argue_state, turn)
	if said == null:
		return
	var mates: int = 0
	while mate_of(id, mates) != null:
		mates += 1
	var who: int = turn % (mates + 1)
	last_argued = said.id
	session().call_shown.emit(body if who == 0 else mate_of(id, who - 1), DeathLines.text(said, CoopSession.locale_of(session())))


# Host: `mate` sets out for the nearest thing worth the walk, if there is one.
func _set_out(id: StringName, data: BalserosData, camp: Camp, mate: int) -> void:
	var from: Vector2 = camp.spots[mate]
	var best: Trip = null
	var best_px: float = data.gather_tiles * IslandLayout.TILE
	for found: Trip in _worth_it(data, camp):
		var at: Vector2 = _place(found.target)
		if from.distance_to(at) < best_px and not _guarded(at, data):
			best = found
			best_px = from.distance_to(at)
	if best == null:
		return
	best.mate = mate
	best.path = _path(from, _place(best.target))
	if best.path.size() < 2 or _length(best.path) > 2.0 * data.gather_tiles * IslandLayout.TILE:
		return
	best.leg_s = _length(best.path) / (data.walk_tiles_s * IslandLayout.TILE)
	best.left_s = best.leg_s
	camp.trip = best
	walk.rpc(String(id), mate, best.path, "")


# Host: whose turn it is to go: one after another, as they bring things. con-algo-en-la-mano: whoever has a player
# beside them lets the next one go; NOBODY while they all do.
func _next_out(camp: Camp, data: BalserosData) -> int:
	var count: int = 0
	for item_id: StringName in camp.taken:
		count += camp.taken[item_id]
	for off: int in camp.looks.size():
		var mate: int = (count + off) % camp.looks.size()
		if not _guarded(camp.spots[mate], data):
			return mate
	return NOBODY


# Host: a trip to each palm with coconuts to spare and each thing the island laid that the group takes
# and has not had its fill of.
func _worth_it(data: BalserosData, camp: Camp) -> Array[Trip]:
	var found: Array[Trip] = []
	var island: SandbarIsland = keeper.travel.island
	if not is_instance_valid(island):
		return found
	var targets: Array[Node2D] = []
	targets.assign(island.palms)
	var lying: Dictionary[StringName, int] = {}
	for pickup: WorldItem in island.laid_pickups():
		targets.append(pickup)
		lying[pickup.item_id] = lying.get(pickup.item_id, 0) + pickup.count
	var keeps: int = data.ground_keeps_each * session().peer_ids().size()
	for target: Node2D in targets:
		var item_id: StringName = _spare(target, data)
		if target is WorldItem and lying.get(item_id, 0) <= keeps:
			continue
		if data.gather_items.has(item_id) and camp.taken.get(item_id, 0) < data.gather_most:
			var trip := Trip.new()
			trip.target = target
			trip.item_id = item_id
			found.append(trip)
	return found


# What a mate could take one of from `target` now, or empty.
static func _spare(target: Variant, data: BalserosData) -> StringName:
	if not is_instance_valid(target) or (target as Node).is_queued_for_deletion():
		return &""
	if target is Palm:
		return Palm.COCONUT_ID if (target as Palm).coconuts > data.palm_keeps else &""
	var lying := target as WorldItem
	if lying == null or lying.count <= 0 or lying.concealed or lying.harvest_hold_s > 0.0:
		return &""
	return lying.item_id


# Where `node` is in the session's space, as every spot here.
func _place(node: Variant) -> Vector2:
	return session().to_local((node as Node2D).global_position)


# Whether a living player stands near enough to `at` to keep what lies there.
func _guarded(at: Vector2, data: BalserosData) -> bool:
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if is_instance_valid(player) and CoopSession.is_alive(player) and not player.left_island \
				and _place(player).distance_to(at) <= data.player_gap_tiles * IslandLayout.TILE:
			return true
	return false


# Host: the trip under way: at the end of the way out the unit is taken, if it still can be; at the end
# of the way back it goes to the pile. Robbed meanwhile, they keep it out of sight.
func _step_trip(id: StringName, data: BalserosData, camp: Camp, delta: float) -> void:
	var trip := camp.trip
	trip.left_s -= delta
	if trip.left_s > 0.0:
		return
	if trip.back:
		camp.trip = null
		if trip.got and not was_robbed(id) and keeper.trade.restock(id, trip.item_id):
			brought.emit(id, trip.item_id)
		return
	if _spare(trip.target, data) == trip.item_id and not _guarded(_place(trip.target), data):
		trip.got = true
		camp.taken[trip.item_id] = camp.taken.get(trip.item_id, 0) + 1
		if trip.target is Palm:
			(trip.target as Palm).coconuts -= 1
		else:
			var lying := trip.target as WorldItem
			lying.count -= 1
			if lying.count <= 0:
				lying.interactable.enabled = false
				lying.queue_free()
	trip.back = true
	trip.left_s = trip.leg_s
	var home: PackedVector2Array = trip.path.duplicate()
	home.reverse()
	walk.rpc(String(id), trip.mate, home, String(trip.item_id) if trip.got else "")


# The way from `from` to beside `to` on the island's ground (deep water is no way), or nothing.
func _path(from: Vector2, to: Vector2) -> PackedVector2Array:
	if _grid == null:
		var built: IslandLayout = keeper.travel.island.built
		_grid = CreatureNav.build(built.terrain, built.size).land
	var path := PackedVector2Array()
	var start: Vector2i = CreatureNav.cell_of(from)
	var goal: Vector2i = CreatureNav.cell_of(to)
	if not CreatureNav.is_open(_grid, start) or not CreatureNav.is_open(_grid, goal):
		return path
	for cell: Vector2i in _grid.get_id_path(start, goal):
		path.append(CreatureNav.center_of(cell))
	# It stops beside the thing, not on it.
	if path.size() > 2:
		path.remove_at(path.size() - 1)
	return path


static func _length(path: PackedVector2Array) -> float:
	var px: float = 0.0
	for at: int in range(1, path.size()):
		px += path[at].distance_to(path[at - 1])
	return px


## Every peer, from the host: mate `mate` of group `npc_id` walks `path` (session coordinates), carrying
## `item_id` (empty: nothing).
@rpc("authority", "call_local", "reliable")
func walk(npc_id: String, mate: int, path: PackedVector2Array, item_id: String) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or balseros_of(id) == null or path.size() > MAX_PATH or not _all_valid(path):
		return
	if mate_of(id, mate) != null:
		_walk(id, mate, path, StringName(item_id))
	elif _told.has(id) and mate >= 0 and mate < (_told[id]["looks"] as PackedStringArray).size():
		# con-algo-en-la-mano: a joiner hears of the trip before the group stands on their screen.
		_told[id]["walk"] = [mate, path, StringName(item_id)]


# This peer: figure `mate` of group `id` walks `path` (session coordinates), from its first point when `there`,
# or from where it stands.
func _walk(id: StringName, mate: int, path: PackedVector2Array, item_id: StringName, there: bool = false) -> void:
	var figure := mate_of(id, mate)
	if figure == null:
		return
	var own: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in path:
		own.append(point - keeper.body_of(id).position)
	var item: ItemData = null
	if balseros_of(id).gather_items.has(item_id):
		item = GameState.content.get_entry(&"items", item_id) as ItemData
	if there and not own.is_empty():
		figure.position = own[0]
	figure.walk(own, balseros_of(id).walk_tiles_s, item.sprite if item != null else null)


# --- the robbery -----------------------------------------------------------------------------------

# Host: `by` completed the hold on group `id`'s pile.
func _on_robbed(by: Node, id: StringName) -> void:
	var player := by as PlayerBody
	if is_host() and NpcRole.can_act(player) and not player.captive:
		rob(id, player)


## Host: `player` robs group `id` of everything in its pile (see the class comment). False with nothing
## in it.
func rob(id: StringName, player: PlayerBody) -> bool:
	var data := balseros_of(id)
	var pile := pile_of(id)
	var goods: Dictionary[StringName, int] = keeper.trade.goods_of(id)
	if data == null or pile == null or goods.is_empty() or was_robbed(id):
		return false
	keeper.trade.sell_out(id)
	for item_id: StringName in goods:
		var left: int = goods[item_id] - player.inventory.add(item_id, goods[item_id])
		if left > 0:
			session().spawn_pickup(item_id, left, keeper.body_of(id).position + pile.position)
	session().run_record.set_flag(data.robbed_flag)
	for peer_id: int in session().peer_ids():
		var each := session().body(peer_id)
		if is_instance_valid(each) and CoopSession.is_alive(each) and not each.left_island:
			each.meters.add(DataEnums.Meter.MORALE, data.rob_morale)
	keeper.call_out.rpc(String(id), String(CALL_ROBBED), 0)
	var robber: int = session().peer_of(player)
	tell_robbed.rpc(String(id), robber)
	robbed.emit(id, robber)
	return true


## Every peer, from the host: group `npc_id` was robbed by `robber`'s player; the notice shows on the HUD.
## la-gente-distingue: it costs everybody on the island Ánimo, so the robber reads that they did it and the others who
## did (`robber` 0: the robber's own words). Whoever is off the island pays nothing and reads nothing.
@rpc("authority", "call_local", "reliable")
func tell_robbed(npc_id: String, robber: int = 0) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or balseros_of(id) == null or session().off_island(multiplayer.get_unique_id()):
		return
	var locale: String = CoopSession.locale_of(session())
	if robber == 0 or robber == multiplayer.get_unique_id():
		last_notice = keeper.talk_of(id).form_text(ROBBED_NOTICE, locale)
	else:
		last_notice = HudText.load_default().line(balseros_of(id).robbed_by_line, locale) % session().player_name(robber)
	if not last_notice.is_empty() and is_instance_valid(_hud) and _hud.notice != null:
		_hud.notice.show_line(last_notice, HudNotice.AUTO_S, HudNotice.Priority.ALERT)


static func _packed(ids: Array[StringName]) -> PackedStringArray:
	var out := PackedStringArray()
	for id: StringName in ids:
		out.append(String(id))
	return out


static func _valid(at: Vector2) -> bool:
	return at.is_finite() and absf(at.x) <= MAX_PX and absf(at.y) <= MAX_PX


static func _all_valid(points: PackedVector2Array) -> bool:
	for point: Vector2 in points:
		if not _valid(point):
			return false
	return true
