class_name NpcKeeper
extends Node
## The run's standing NPCs (first-voices). A child named Npcs of the run's IslandTravel on every
## peer (the travel stays when an island's furniture goes), so its RPCs reach the same node.
## - Host: each time an island loads, every NPC whose spawn rule lets it stand there is placed
##   beside its rule's POI (NpcPlacement) and every peer is told where (`place`); a joiner is told
##   on arrival. An NPC is told again each time its island loads, so a restart keeps it.
## - Every peer: stands the NPC in the session at the same path (`Npc<Id>`), freed with the
##   island's furniture, and keeps whether its favour is done (`set_quest`), which the prompt reads.
## - Host: a player's completed hold on the NPC's talk point is a talk. NpcTalk says which lines
##   that player hears; when they hand over the favour the host checks their inventory, takes the
##   materials, pays the reward (what does not fit lies at the NPC's feet, or by the nearest of a camp's people) and tells every peer
##   the favour is done. Only the player who talked is sent the lines (`hear`).
## - The peer that talked: its HUD's talk panel plays the lines (local; nothing pauses), and after
##   a first meeting its libreta gets one line about the NPC, from `<npc id>_libreta`.
## Nothing is kept between runs. Works the same with exactly one player offline.
## la-foto: an NPC's later favours are paid the same way (the first open one the player can pay), every
## peer and a joiner are told (`set_favour`), and a favour that pays JOIN_PARTY makes the NPC join the
## party through the companion keeper once the talk is said.
## The people changes (trade, el-chivato, el-lanchero, candado-de-domino) hang their own keepers
## under this one (`roles`, each an NpcRole at the same path on every peer, with its own RPCs): a
## role may answer a talk in place of NpcTalk, word the prompt, and hear where an NPC was stood.
## la-farera: a talk's last line may end with choices (NpcChoices, the last role): the host notes it
## for the player who talked, whose peer opens the choice panel when the talk has run to its end.
## la-gente-distingue: a favour's word to every peer carries who paid it, so whoever was asked for it too
## and is still at it reads that a friend did it (`last_notice`).

## Every peer: an NPC stands on this island.
signal placed(npc_id: StringName)
## This peer: its player was told these lines (`first`: the first meeting).
signal heard(npc_id: StringName, line_ids: Array[StringName], first: bool)
## Every peer: an NPC's favour was done for the party.
signal quest_changed(npc_id: StringName, done: bool)
## Every peer, la-foto: one of an NPC's later favours was done for the party.
signal favour_changed(npc_id: StringName, quest_id: StringName, done: bool)

const NODE_NAME: StringName = &"Npcs"
const BODY_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const BODY_NAME: String = "Npc%s"
const CONTENT_TYPE: StringName = &"npcs"
## The libreta lines about an NPC: the dialogue `<npc id>_libreta`, state `met`.
const LIBRETA_ID: String = "%s_libreta"
const LIBRETA_STATE: StringName = &"met"
## otra-vez-en-la-libreta: the same for a player who met them in an earlier run.
const LIBRETA_KNOWN_STATE: StringName = &"known"
## la-gente-distingue: a friend paid the errand this player was asked for (HudText).
const ERRAND_PAID: StringName = &"errand_paid_by"
const NOTE_KEY: String = "npc_%s"
## cuento-completo: the state of that dialogue for a first talk that opens in the talk state it names (Ramón by his
## boat, `met_esperanza_ii_greet`), with a note of its own; without one the talk writes the lines of any first meeting.
const LIBRETA_MET_AT: String = "met_%s"
const LIBRETA_KNOWN_AT: String = "known_%s"
const NOTE_KEY_AT: String = "npc_%s_%s"
## A sanity bound on a host message.
const MAX_HEARD: int = 16
## los-pies-de-el-loco: how many cells round a heavy find nobody stands on.
const FIND_GAP: int = 1

var travel: IslandTravel
var session: CoopSession
## Every peer: each NPC's talk state by id. Only the host's `talk` is ever called; a client reads
## `quest_done`, the lines and the prompt's words.
var talks: Dictionary[StringName, NpcTalk] = {}
## This peer's talk panel, or null before `open` and after the HUD goes.
var panel: NpcTalkPanel
## This peer: the line ids its player heard last.
var last_heard: Array[StringName] = []
## lo-que-me-pidieron, this peer: the favours whose offer its player heard, quest id -> true.
var offers_heard: Dictionary[StringName, bool] = {}
## This peer: the id of the line an NPC last called out over its head.
var last_call: StringName = &""
## la-gente-distingue, this peer: what it read last about an errand a friend paid.
var last_notice: String = ""
## a-grito-limpio, this peer: which words each shout ashore shows in here.
var gritos := Gritos.new()
# Every peer: NPC id -> {index: int, position: Vector2, layout: StringName}, as the host said.
var _placements: Dictionary[StringName, Dictionary] = {}
# Host: NPC id -> the island indices it has stood on this run (NpcData.max_per_run).
var _stood_on: Dictionary[StringName, Array] = {}
# This peer: the NPCs its own player has met, and the one whose libreta line waits for the panel.
var _met_here: Dictionary[StringName, bool] = {}
var _note_for: StringName = &""
# cuento-completo: the state that first talk opened in.
var _note_state: StringName = &""
## The role keepers, in the order they are asked: the informer, the boatman, the trader, the locks,
## the skipper by his boat (la-caleta), then the rest.
var roles: Array[NpcRole] = []
var trade: TradeKeeper
var informers: InformerKeeper
var boatmen: BoatmanKeeper
var locks: DominoKeeper
var comite: ComiteKeeper
var inspectors: InspectorKeeper
## los-lancheros: the smugglers of the go-fast boat.
var smugglers: SmugglersKeeper
var consignas: ConsignaKeeper
## los-otros-balseros: the groups of other balseros, their mates and their pile.
var balseros: BalserosKeeper
var companions: CompanionKeeper
## la-caleta: a skipper who stands by his own boat talks about it, and sails with it.
var skippers: CarrierTalkKeeper
## las-nasas: what a spawn rule lays round its NPC for a favour once it is asked.
var favour_lays: FavourLays
## la-farera: the choices a talk's last line may end with (asked last; it never answers a talk).
var choices: NpcChoices
## la-leccion: Caridad's lesson, which ends her talk with her ask at night (before the choices).
var leccion: LeccionRole
## pies-secos: who talks about a sign a player has read (the piling's board).
var sign_talk: SignTalkKeeper
## se-corrio-la-bola: what the companions say about what just happened.
var news: NewsKeeper
## se-habla-a-bordo: what they say on a crossing.
var sea_talk: SeaTalkKeeper
# Host: NPC id -> the cell it stands on, on the island the host is on.
var _cells: Dictionary[StringName, Vector2i] = {}
# Host (con-quien-hablas): NPC id -> the cell nearest their place, where they stand unless a palm hides it or
# something there takes the button: what the island's dice go by (`cells_drawn`).
var _drawn: Dictionary[StringName, Vector2i] = {}
# Host (con-quien-hablas): the cells the found pages of the island the host is on lie on (`pages_here`).
var _pages: Array[Vector2i] = []
# Host (las-nasas): route id -> {npc: StringName, index: int}, each route an NPC's favour granted and
# the island it was granted on, so that island loading anew grants it again where he stands again.
var _granted: Dictionary[StringName, Dictionary] = {}
var _errand_text: HudText = HudText.load_default()
# This peer: the NPC whose talk its panel is playing.
var _talking_to: StringName = &""
var _hud: RunHud = null


## Makes the keeper of `to`'s run and, on the host, places the NPCs of the island it is on.
static func attach(to: IslandTravel) -> NpcKeeper:
	var keeper := NpcKeeper.new()
	keeper.name = NODE_NAME
	keeper.travel = to
	keeper.session = to.session
	to.add_child(keeper)
	keeper._add_roles()
	to.island_loaded.connect(keeper._on_island_loaded)
	to.session.join_state_sent.connect(keeper._tell_joiner)
	keeper._place_all()
	for role: NpcRole in keeper.roles:
		role.island_ready()
	return keeper


## The keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> NpcKeeper:
	var keeper_travel := IslandTravel.of(of_session) if of_session != null else null
	if keeper_travel == null:
		return null
	return keeper_travel.get_node_or_null(NodePath(NODE_NAME)) as NpcKeeper


## The run's HUD is up: the talk panel goes on it. While it shows, the HUD's prompt hides as it
## does under a sign note.
func open(hud: RunHud) -> void:
	_hud = hud
	panel = NpcTalkPanel.new()
	hud.add_child(panel)
	panel.bind(session, hud)
	hud.follow_list(panel)
	# en-la-cosa: a death is not told over a talk.
	hud.mate_watch.talking = panel.is_open
	panel.closed.connect(_after_talk)
	panel.finished.connect(_talk_finished)
	for role: NpcRole in roles:
		role.open(hud)


## The talk state of NPC `id` (made on first use), or null for an id the content does not have.
func talk_of(id: StringName) -> NpcTalk:
	if not talks.has(id):
		var npc := GameState.content.get_entry(CONTENT_TYPE, id) as NpcData
		if npc == null:
			return null
		talks[id] = NpcTalk.create(npc, GameState.content, travel.run_seed())
	return talks[id]


## The NPC `id` standing on this island, or null.
func body_of(id: StringName) -> NpcBody:
	return session.get_node_or_null(NodePath(_body_name(id))) as NpcBody


## Whether this peer's own player has met NPC `id` this run.
func met(id: StringName) -> bool:
	return _met_here.has(id)


## Host: whether `player` has talked to NPC `id`, by his own boat too (trato-junto-al-bote): what a trade
## or a choice asks first.
func has_talked(id: StringName, player: PlayerBody) -> bool:
	var talk := talk_of(id)
	if talk == null or player == null:
		return false
	return talk.has_met(player.get_instance_id()) or (skippers != null and skippers.met_by_boat(id, player.get_instance_id()))


## The prompt's words over NPC `id` for `by` in `locale`: the favour's hand-over once this peer's
## player has met the NPC, the favour is open and `by` holds what it asks; else the talk.
func prompt_for(id: StringName, by: PlayerBody, locale: String) -> String:
	var talk := talk_of(id)
	if talk == null:
		return ""
	for role: NpcRole in roles:
		var words: String = role.prompt(id, by, talk, locale, met(id))
		if not words.is_empty():
			return words
	# la-foto: the hand-over of the first open favour `by` can pay ("Darle la foto a Ramón").
	var held: QuestData = talk.payable(by) if met(id) else null
	return talk.prompt_text(locale, held != null, held)


## Whether NPC `id` does not trade now: any role may close it (the Comité's post by night).
func trade_closed(id: StringName) -> bool:
	for role: NpcRole in roles:
		if role.closes_trade(id):
			return true
	return false


## Host: the cells the NPCs placed on this island stand on (a lock is not put on one).
func cells_taken() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(_cells.values())
	return cells


## Host (con-quien-hablas, npcs-dialogue "Whoever talks is seen"): the cell nearest each NPC's place, whether
## or not they stepped aside from it to be seen. What is laid by dice, or round them (the locked box, the
## slogans, a favour's things, the pages, the boatman's parts), is drawn by these, so nothing of an island moved
## when its people did; and then, on its own, off the cells they do stand on.
func cells_drawn() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(_drawn.values())
	return cells


## Host (con-quien-hablas): the cell nearest NPC `id`'s place (`cells_drawn`), or NpcPlacement.NO_CELL.
func cell_drawn(id: StringName) -> Vector2i:
	return _drawn.get(id, NpcPlacement.NO_CELL)


## Host (con-quien-hablas): the cells of what stands on the island for good and answers the button: its own
## (NpcPlacement.fixed_things), the arrow post, the set pieces, the manual and the place of Ánimo. Nobody is
## stood right beside one while there is room elsewhere.
func things_here() -> Array[Vector2i]:
	var cells: Array[Vector2i] = NpcPlacement.fixed_things(travel.island.built)
	var post: Vector2i = RumboKeeper.cell_on(travel)
	if post != RumboKeeper.NO_CELL:
		cells.append(post)
	for node: Node in session.get_children():
		if node is SetPieceSite and not node.is_queued_for_deletion():
			cells.append((node as SetPieceSite).cell)
	var manual := ManualPuzzle.of(session)
	if manual != null:
		cells.append_array(manual.cells_taken())
	var places := AnimoPlaces.of(session)
	if places != null:
		cells.append_array(places.cells_taken())
	return cells


## Host (con-quien-hablas): where the found pages lie, or would lie if they came up, on the island the host is
## on (FoundPages.cells_by): no mate and no pile is stood on one, nor anybody right beside it while there is
## room elsewhere.
func pages_here() -> Array[Vector2i]:
	return _pages.duplicate()


## Host (los-de-la-duna, npcs-dialogue "Out of the hurricane's sea"): the ground the hurricane's sea will
## take on the island the host is on, as the tide keeps it: nobody camps there. Empty on any other island.
func sea_takes() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var chain := GameState.content.get_entry(&"chains", IslandSource.source_id(travel.island.layout)) as ChainData
	var storm: WeatherData = HurricaneKeeper.boss_weather(chain)
	if storm == null or storm.water_rise_tiles <= 0:
		return cells
	var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(travel.island.built)
	for cell: Vector2i in rings:
		if rings[cell] <= storm.water_rise_tiles:
			cells.append(cell)
	return cells


## Host (los-pies-de-el-loco, island-generation "Heavy finds and the people"): the cells of the island's
## heavy finds and those round them, where nobody stands: at least two tiles apart, the interact button
## tells the one from the other (the nearest wins, and El Loco stood on his own battery).
func finds_take() -> Array[Vector2i]:
	return IslandLayout.with_round(HeavyLoads.laid_cells(travel.island.built, travel.island.layout, travel.history.current_index()), FIND_GAP)


## Host (cada-cosa-a-mano, island-generation "Every thing within a hand's reach"): the cells the island's
## ways off and its fixed finds need, where nobody stands and no box, sign or camp is put: the ground of the
## raft with its jobs, each carrier's shore (not `own_route`'s, for whoever waits by it), the manual's stand
## and pages, the place of Ánimo and the buried caches. The same each time the island loads (a carrier
## granted during the stay is left out: it was laid after the people).
func ways_take(own_route: StringName = &"") -> Array[Vector2i]:
	var built: IslandLayout = travel.island.built
	var cells: Array[Vector2i] = IslandLayout.raft_berth(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site))
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes != null:
		for route_id: StringName in routes.sightings:
			if route_id != own_route and not routes.granted.has(route_id) and is_instance_valid(routes.sightings[route_id]):
				cells.append_array(IslandLayout.with_round([CreatureNav.cell_of(routes.sightings[route_id].position)]))
	var manual := ManualPuzzle.of(session)
	if manual != null:
		cells.append_array(manual.cells_taken())
	var places := AnimoPlaces.of(session)
	if places != null:
		cells.append_array(places.cells_taken())
	var buried := session.get_node_or_null(NodePath(BuriedCaches.NAME)) as BuriedCaches
	if buried != null:
		cells.append_array(buried.cells)
	return cells


## Host: the ids of the NPCs placed on the island the host is on.
func cells_placed() -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(_cells.keys())
	return ids


## Host (las-nasas, escape-routes "A route granted by an effect"): offers route `route_id` on the island
## the host is on, carried by NPC `npc_id`, its carrier nearest `near` (IslandRoutes.grant), and
## remembers it so the island loading anew grants it again. False when the island's routes refuse.
func grant_route(route_id: StringName, npc_id: StringName, near: Vector2i) -> bool:
	if not session.multiplayer.is_server():
		return false
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes == null or not routes.grant(route_id, npc_id, near):
		return false
	_granted[route_id] = {"npc": npc_id, "index": travel.history.current_index()}
	return true


## Every peer: NPC `id` is gone from the island (the boatman left): its body goes and a later
## island load does not stand it again.
func withdraw(id: StringName, joins: bool = false) -> void:
	# que-cuadre: they stand beside whoever was hearing them out, so the talk goes on to its last line.
	if joins and panel != null and is_instance_valid(panel):
		panel.go_on_without(body_of(id), func() -> bool:
			var joined: CompanionKeeper.Member = companions.members.get(id)
			return joined == null or joined.where == CompanionKeeper.Where.ISLAND)
	_placements.erase(id)
	_cells.erase(id)
	_drawn.erase(id)
	var body := body_of(id)
	if body != null:
		session.remove_child(body)
		body.queue_free()


# The role keepers: children at fixed names, so their RPCs reach the same node on every peer.
func _add_roles() -> void:
	informers = InformerKeeper.new()
	boatmen = BoatmanKeeper.new()
	trade = TradeKeeper.new()
	locks = DominoKeeper.new()
	roles = [informers, boatmen, trade, locks]
	# la-caleta: a skipper by his own moored boat talks about the boat (his rule names its route).
	skippers = CarrierTalkKeeper.new()
	roles.append(skippers)
	# las-nasas: lays what a favour asks for once it is asked (it never answers a talk).
	favour_lays = FavourLays.new()
	roles.append(favour_lays)
	# comite-del-cayo, el-inspector, las-consignas: asked after the four above, except that the
	# post and the inspector answer a talk before anyone else's default.
	comite = ComiteKeeper.new()
	inspectors = InspectorKeeper.new()
	consignas = ConsignaKeeper.new()
	roles.append_array([comite, inspectors, consignas] as Array[NpcRole])
	# los-lancheros: the smugglers' crew answers its own talks (the deal, the robbery).
	smugglers = SmugglersKeeper.new()
	roles.append(smugglers)
	# los-otros-balseros: a group answers its own talks once the party robbed it.
	balseros = BalserosKeeper.new()
	roles.append(balseros)
	# papo: the companions who join the party (asked last: it answers only for NPCs with a companion block).
	companions = CompanionKeeper.new()
	roles.append(companions)
	# se-corrio-la-bola: what the companions say about what just happened (it never answers a talk).
	news = NewsKeeper.new()
	roles.append(news)
	# se-habla-a-bordo: and on a crossing (it never answers a talk).
	sea_talk = SeaTalkKeeper.new()
	roles.append(sea_talk)
	# pies-secos: the exchange about a sign that was read (it never answers a talk).
	sign_talk = SignTalkKeeper.new()
	roles.append(sign_talk)
	# la-leccion: Caridad's lesson words the end of her talk (never when its last line has choices).
	leccion = LeccionRole.new()
	roles.append(leccion)
	# la-farera: the choices a talk ends with, after every role has worded the lines.
	choices = NpcChoices.new()
	roles.append(choices)
	for role: NpcRole in roles:
		role.keeper = self
		role.name = role.node_name()
		add_child(role)
	session.join_state_sent.connect(_tell_joiner_roles)


func _tell_joiner_roles(peer_id: int) -> void:
	if not session.multiplayer.is_server():
		return
	for role: NpcRole in roles:
		role.tell_joiner(peer_id)


# --- placing ---------------------------------------------------------------------------------------

func _on_island_loaded(_loaded: SandbarIsland) -> void:
	_show_placed()
	_place_all()
	for role: NpcRole in roles:
		role.island_ready()


# Host: every NPC whose rule lets it stand on this island is placed, and every peer is told.
func _place_all() -> void:
	if not session.multiplayer.is_server() or travel.island == null:
		return
	var index: int = travel.history.current_index()
	var island_id: StringName = IslandSource.source_id(travel.island.layout)
	# el-faro-apagado (npcs-dialogue "An NPC a chain variant leaves out"): whoever the island's chain
	# variant leaves out stands nowhere on it, whatever their rules say (Caridad on the dark lighthouse).
	var absent: Array[StringName] = ChainVariants.absent_npc_ids(travel.island.layout)
	_cells.clear()
	_drawn.clear()
	_pages.clear()
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	var offered: Array[StringName] = []
	if routes != null:
		for route: RouteData in routes.offered:
			offered.append(route.id)
	# dayana: the run's companion lot says which companions stand this run, and on which island.
	var lot: Dictionary[StringName, int] = CompanionLot.plan_for(travel.run_seed(), GameState.content)
	var closed: Array[Vector2i] = sea_takes()
	closed.append_array(finds_take())
	# Two NPCs of one island never share a cell: the second takes the next nearest. los-rumbos: nor does an NPC
	# stand on the arrow post's cell.
	var post: Vector2i = RumboKeeper.cell_on(travel)
	if post != RumboKeeper.NO_CELL:
		closed.append(post)
	var pois: Array[Dictionary] = _pois(island_id, index)
	var ground: Array[Vector2i] = NpcPlacement.standing_ground(travel.island.built)
	var rules: Dictionary[StringName, NpcSpawnRuleData] = {}
	var anchors: Dictionary[StringName, Vector2i] = {}
	for id: StringName in _in_turn(island_id, index, offered):
		if absent.has(id):
			continue
		var npc := GameState.content.get_entry(CONTENT_TYPE, id) as NpcData
		var rule := NpcPlacement.rule_for(npc, island_id, index, offered)
		if rule == null or not _may_stand(npc, index) or _is_gone(id, index):
			continue
		# la-gente-del-cayo: a rolled rule stands its NPC on some runs only (la señora del cayo).
		if not NpcPlacement.rolls_in(id, rule, travel.run_seed(), index):
			continue
		if rule == CompanionLot.lot_rule(npc) and lot.get(id, -1) != index:
			continue
		# yunior: a companion that rolls on its own stands only on the island its roll picked.
		if rule == CompanionLot.own_rule(npc) and CompanionLot.own_island(travel.run_seed(), npc) != index:
			continue
		# yusnavy: at most CompanionLot.MAX_PER_RUN companions stand in a run, Papo's wreck counted:
		# a companion new to the run stands only while fewer have stood before it. la-foto: one that
		# joins by a favour (Ramón) stands by its own rules and is not counted.
		if CompanionLot.counts(npc) and not _stood_on.has(id) and _companions_stood() >= CompanionLot.MAX_PER_RUN:
			continue
		# papo: a rule that names a route stands the NPC beside its carrier (the wreck's launch).
		var anchor: Vector2i = NpcPlacement.anchor_of(pois, rule.poi_id)
		if not rule.route_id.is_empty():
			var sighting := routes.sightings.get(rule.route_id) as RouteSighting
			if not is_instance_valid(sighting):
				continue
			anchor = CreatureNav.cell_of(sighting.position)
		# tania: a rule may stand the NPC beside the island's hut (the coast cay's observation post).
		if rule.stand_by_hut and not travel.island.built.hut_cells.is_empty():
			anchor = travel.island.built.hut_cells[0]
		# marisol: or under a palm (the sandbar's last palm in reading order).
		if rule.stand_by_palm and not travel.island.built.palms.is_empty():
			var palms: Array[Vector2i] = travel.island.built.palms
			anchor = palms[posmod(rule.palm, palms.size())]
		var cell: Vector2i = _cell_by(rule, anchor, closed, cells_drawn(), ground)
		if cell == NpcPlacement.NO_CELL:
			continue
		_drawn[id] = cell
		rules[id] = rule
		anchors[id] = anchor
		var stood: Array = _stood_on.get(id, [])
		if not stood.has(index):
			stood.append(index)
		_stood_on[id] = stood
	# con-quien-hablas: everybody has a place; now each steps aside from it who would not be seen there, or
	# would share the button with a thing that stays, the pages that will lie by the places among them.
	_pages = FoundPages.cells_by(travel.island.built, pois, cells_drawn(), travel.run_seed(), index, ChainVariants.variant_id(travel.island.layout), ground)
	var shun: Dictionary[Vector2i, NpcPlacement.InView] = NpcPlacement.shunned(travel.island.built, things_here() + _pages)
	for id: StringName in rules:
		var cell: Vector2i = _cell_by(rules[id], anchors[id], closed, cells_taken(), ground, shun)
		if cell == NpcPlacement.NO_CELL:
			cell = _drawn[id]
		_cells[id] = cell
		place.rpc(String(id), index, IslandLayout.cell_center(cell), talk_of(id).quest_done, travel.history.current_id())
		for role: NpcRole in roles:
			role.npc_placed(id, index, cell)
		# las-nasas: the island loaded anew keeps the route his favour granted on it.
		for route_id: StringName in _granted:
			var grant_of: Dictionary = _granted[route_id]
			if grant_of["npc"] == id and grant_of["index"] == index and routes != null:
				routes.grant(route_id, id, cell)


# Host: the cell an NPC stands on by `rule` beside `anchor`, off `closed` and off the cells `people` stand on.
# cada-cosa-a-mano: nor where the button is wanted for something else, unless there is nowhere else.
# con-quien-hablas: `ground`, the island's `NpcPlacement.standing_ground`; `shun`, the cells that are poor to
# talk on, when they count.
func _cell_by(rule: NpcSpawnRuleData, anchor: Vector2i, closed: Array[Vector2i], people: Array[Vector2i], ground: Array[Vector2i], shun: Dictionary[Vector2i, NpcPlacement.InView] = {}) -> Vector2i:
	var occupied: Array[Vector2i] = people + closed
	var kept: Array[Vector2i] = occupied + ways_take(rule.route_id)
	var cell: Vector2i = NpcPlacement.cell_for(travel.island.built, anchor, kept, rule.stand_terrains, people, rule.apart_tiles, shun, ground)
	if cell == NpcPlacement.NO_CELL:
		cell = NpcPlacement.cell_for(travel.island.built, anchor, occupied, rule.stand_terrains, people, rule.apart_tiles, shun, ground)
	return cell


# Host: every NPC's id in the order they are stood: by id, and those who keep apart from the rest
# (cada-uno-en-su-lao: `apart_tiles`) after everybody else, so they know who to keep apart from.
func _in_turn(island_id: StringName, index: int, offered: Array[StringName]) -> Array[StringName]:
	var first: Array[StringName] = []
	var last: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(CONTENT_TYPE):
		var rule := NpcPlacement.rule_for(GameState.content.get_entry(CONTENT_TYPE, id) as NpcData, island_id, index, offered)
		if rule != null and rule.apart_tiles > 0:
			last.append(id)
		else:
			first.append(id)
	first.append_array(last)
	return first


# Host, yusnavy: how many companions have stood somewhere this run (la-foto: those that join on a
# talk; one that joins by a favour is not counted).
func _companions_stood() -> int:
	var count: int = 0
	for id: StringName in _stood_on:
		var npc := GameState.content.get_entry(CONTENT_TYPE, id) as NpcData
		if CompanionLot.counts(npc):
			count += 1
	return count


# Host: a role says NPC `id` no longer stands on island `index` (the boatman who left).
func _is_gone(id: StringName, index: int) -> bool:
	for role: NpcRole in roles:
		if role.is_gone(id, index):
			return true
	return false


# NpcData.max_per_run: an NPC stands on at most that many islands of a run (0: no limit); an
# island it already stood on keeps it.
func _may_stand(npc: NpcData, index: int) -> bool:
	var stood: Array = _stood_on.get(npc.id, [])
	return npc.max_per_run <= 0 or stood.has(index) or stood.size() < npc.max_per_run


# The POIs of the island the host is on: a chain's generated island keeps them; a handmade layout
# has none.
func _pois(island_id: StringName, index: int) -> Array[Dictionary]:
	var chain: ChainData = travel.chain_overrides.get(island_id, GameState.content.get_entry(&"chains", island_id) as ChainData)
	if chain == null or GameState.content.get_entry(&"islands", island_id) != null:
		return []
	return IslandSource.generated_island(chain, index, travel.run_seed(), GameState.content).pois


## Every peer, from the host: NPC `npc_id` stands at `at` (session coordinates) on island number
## `index` of layout `layout` (empty: any), its favour done or not. Anything not from the host, or not shaped like this, is ignored.
@rpc("authority", "call_local", "reliable")
func place(npc_id: String, index: int, at: Vector2, quest_done: bool, layout: StringName = &"") -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or not at.is_finite() or index < 1 or index > CoopSession.MAX_ISLAND_INDEX:
		return
	var talk := talk_of(id)
	if talk == null:
		return
	talk.quest_done = quest_done
	_placements[id] = {"index": index, "position": at, "layout": layout}
	_show_placed()


## Every peer: whether what the host put on island number `index` of layout `layout` is on the island
## this peer is on. The number alone does not say: the secret cay keeps the number of the island it
## was reached from. An empty `layout` is any.
func stands_here(index: int, layout: StringName) -> bool:
	return index == travel.history.current_index() and (layout.is_empty() or layout == travel.history.current_id())


# Stands every NPC placed on the island this peer is on that is not standing yet.
func _show_placed() -> void:
	for id: StringName in _placements:
		var spot: Dictionary = _placements[id]
		if not stands_here(spot["index"], spot["layout"]):
			continue
		# lo-que-si-hay: what this island has nothing for is neither asked nor kept in the libreta here.
		talks[id].set_not_here(FavourLays.laid_elsewhere(talks[id].npc, favour_lays.rule_here(talks[id].npc, spot["index"])))
		if body_of(id) != null:
			continue
		var body := BODY_SCENE.instantiate() as NpcBody
		body.name = _body_name(id)
		body.position = spot["position"]
		body.setup(talks[id].npc, self)
		session.add_child(body)
		body.interactable.interacted.connect(_on_talked.bind(id))
		placed.emit(id)


# Host: a joiner or a rejoined player hears where the NPCs stand.
func _tell_joiner(peer_id: int) -> void:
	if not session.multiplayer.is_server():
		return
	for id: StringName in _placements:
		var spot: Dictionary = _placements[id]
		place.rpc_id(peer_id, String(id), spot["index"], spot["position"], talks[id].quest_done, spot["layout"])
	# la-foto: and which later favours are done, standing NPC or not (Ramón walks with the party once
	# his is done).
	for id: StringName in talks:
		# los-encargos: a joined companion's first favour too (it stands nowhere once it walks along).
		if talks[id].quest_done and not _placements.has(id):
			set_quest.rpc_id(peer_id, String(id), true)
		for quest_id: StringName in talks[id].later_done():
			set_favour.rpc_id(peer_id, String(id), String(quest_id), true)


# --- talking (host) --------------------------------------------------------------------------------

# Host: `by` completed the hold on NPC `id`'s talk point (interactions run only on the host).
func _on_talked(by: Node, id: StringName) -> void:
	var player := by as PlayerBody
	var talk := talk_of(id)
	var npc_body := body_of(id)
	if player == null or talk == null or npc_body == null or not session.multiplayer.is_server():
		return
	var key: int = player.get_instance_id()
	var result: Dictionary = {}
	for role: NpcRole in roles:
		result = role.talk(id, player, talk)
		if not result.is_empty():
			break
	if result.is_empty():
		result = talk.talk(key, talk.has_met(key) and talk.can_pay(player), player)
		var paid: QuestData = talk.favour(StringName(result.get("quest", &""))) if result["paid"] else null
		if paid != null:
			settle_favour(talk, paid, player, npc_body.position)
		# las-nasas: a favour asked in this talk may lay what it asks for (FavourLays); la-farera: the
		# first favour's offer at a first meeting too (Caridad's drums).
		var asked := StringName(result.get("offered", result.get("asked", &"")))
		if not asked.is_empty():
			for role: NpcRole in roles:
				role.favour_asked(id, asked)
		# el-inspector: a role may put other lines in the place of the NPC's own (what was taken
		# and paid above does not change).
		var said: Array[StringName] = []
		said.assign(result["lines"])
		for role: NpcRole in roles:
			said = role.reword(id, said, player, talk)
		result["lines"] = said
	var said_ids: Array[StringName] = []
	said_ids.assign(result["lines"])
	# se-corrio-la-bola: what the NPC heard about the party goes into the talk.
	if not result["paid"]:
		said_ids = talk.with_news(said_ids, key, player)
	# la-farera: the talk's last line is the one a choice may answer (every talk replaces it).
	if choices != null:
		choices.note_said(player, id, said_ids)
	say_to(player, id, said_ids, result["first"])


## Host: favour `favour` of `talk`'s NPC, already marked done on `talk`, is paid by `player` at `at`:
## its steps take and its rewards give (`_pay`), every peer is told, and every role hears it is done.
## los-encargos: the one pay path for a standing NPC's favours and a joined companion's (paid at its
## talk point by the companion keeper).
func settle_favour(talk: NpcTalk, favour: QuestData, player: PlayerBody, at: Vector2) -> void:
	if talk == null or favour == null or not session.multiplayer.is_server():
		return
	var id: StringName = talk.npc.id
	_pay(talk, favour, player, at)
	# la-foto: the first favour keeps its own message; a later one has its own.
	var payer: int = session.peer_of(player)
	if favour == talk.quest:
		set_quest.rpc(String(id), true, payer)
	else:
		set_favour.rpc(String(id), String(favour.id), true, payer)
	for role: NpcRole in roles:
		role.favour_done(id)


## Host: NPC `id` says the lines `line_ids` to `player` alone: on the host's own HUD, or sent to the
## player's peer (`hear`). `first`: their first meeting. papo: the companion's talks come this way too.
func say_to(player: PlayerBody, id: StringName, line_ids: Array[StringName], first: bool) -> void:
	if player == null or line_ids.is_empty() or not session.multiplayer.is_server():
		return
	if news != null:
		news.talked()
	var lines := PackedStringArray()
	for line_id: StringName in line_ids:
		lines.append(String(line_id))
	var peer: int = session.peer_of(player)
	if peer == session.multiplayer.get_unique_id():
		_hear(id, lines, first)
	elif session.peer_ids().has(peer) and not session.is_dropped(peer):
		hear.rpc_id(peer, String(id), lines, first)


# Host: the favour's steps take what they ask from `player` and its rewards are paid to them; an
# item that does not fit their inventory lies at the NPC's feet, or by the nearest of a camp's people. The run records the favour.
# la-foto: JOIN_PARTY makes the NPC it names (this one when it names none) join the party from `at`
# once the talk is said (the companion keeper). las-nasas: GRANT_ROUTE offers its route on this island,
# carried by this NPC (`grant_route`). la-farera (npcs-dialogue "A reward with conditions"): a reward
# that names conditions is paid only when they hold for `player` (a condition scoped to any player
# tests every standing player of the session); the rest is paid as usual.
func _pay(talk: NpcTalk, favour: QuestData, player: PlayerBody, at: Vector2) -> void:
	for step: QuestStepData in favour.steps:
		for effect: EffectData in step.on_complete:
			EffectApplier.apply(effect, player, player)
	for effect: EffectData in favour.rewards:
		if not effect.conditions.is_empty() and not ConditionCheck.all_hold(effect.conditions, player):
			continue
		if effect.kind == EffectData.Kind.JOIN_PARTY:
			if companions != null:
				companions.join_later(effect.ref_id if not effect.ref_id.is_empty() else talk.npc.id, at)
			continue
		# las-nasas: a route the favour grants is carried by this NPC, from where he stands.
		if effect.kind == EffectData.Kind.GRANT_ROUTE:
			grant_route(effect.ref_id, talk.npc.id, CreatureNav.cell_of(at))
			continue
		if effect.kind != EffectData.Kind.GIVE_ITEM:
			EffectApplier.apply(effect, player, player)
			continue
		var left: int = effect.count - player.inventory.add(effect.ref_id, effect.count)
		if left > 0:
			var giver := body_of(talk.npc.id)
			session.spawn_pickup(effect.ref_id, left, giver.hands_over_at(player) if giver != null else at)
	session.run_record.set_flag(talk.done_flag(favour))


## Every peer, from the host: NPC `npc_id`'s favour is done (or not) for the party. `payer`: whose player
## just paid it; 0 for nobody now (a joiner is told what was done before).
@rpc("authority", "call_local", "reliable")
func set_quest(npc_id: String, done: bool, payer: int = 0) -> void:
	var talk := talk_of(StringName(npc_id)) if _is_from_host() else null
	if talk == null:
		return
	talk.quest_done = done
	_tell_paid(talk, talk.quest, payer)
	quest_changed.emit(talk.npc.id, done)


## Every peer, from the host, la-foto: NPC `npc_id`'s later favour `quest_id` is done (or not) for
## the party, paid by `payer`'s player (as `set_quest`). An id the NPC has no favour of is ignored.
@rpc("authority", "call_local", "reliable")
func set_favour(npc_id: String, quest_id: String, done: bool, payer: int = 0) -> void:
	var talk := talk_of(StringName(npc_id)) if _is_from_host() else null
	if talk == null or talk.favour(StringName(quest_id)) == null:
		return
	talk.set_done(StringName(quest_id), done)
	_tell_paid(talk, talk.favour(StringName(quest_id)), payer)
	favour_changed.emit(talk.npc.id, StringName(quest_id), done)


# la-gente-distingue: `payer`'s player paid `favour`: a player who was asked for it too, and may be out looking for
# what it takes, is told who did it and whose it was. Nobody else is: what they never heard of, or keeps a choice
# quiet (Yunior's watch), stays with whoever did it. At sea there are no errands (Encargos).
func _tell_paid(talk: NpcTalk, favour: QuestData, payer: int) -> void:
	var own: int = session.multiplayer.get_unique_id()
	if payer == 0 or payer == own or favour == null or session.off_island(own):
		return
	if not offers_heard.has(favour.id):
		return
	var locale: String = CoopSession.locale_of(session)
	var whose: String = talk.npc.get_display_name(locale)
	var words: PackedStringArray = whose.split(" ")
	if words.size() > 1 and words[1] == words[1].to_lower():
		# Not a name of their own but what they are, article first: "lo de los balseros", "lo del turista".
		whose = whose.left(1).to_lower() + whose.substr(1)
	var line: String = (_errand_text.line(ERRAND_PAID, locale) % ["%s", whose]).replace("de el ", "del ")
	last_notice = line % session.player_name(payer)
	if is_instance_valid(_hud) and _hud.notice != null:
		_hud.notice.show_line(last_notice, HudNotice.AUTO_S, HudNotice.Priority.NEWS)


## The peer whose player talked, from the host: the lines NPC `npc_id` says to them, in order.
@rpc("authority", "call_remote", "reliable")
func hear(npc_id: String, line_ids: PackedStringArray, first: bool) -> void:
	if _is_from_host() and line_ids.size() <= MAX_HEARD:
		_hear(StringName(npc_id), line_ids, first)


## Every peer, from the host: NPC `npc_id` calls out line `index` (wrapping) of its dialogue state
## `state_name`, shown over it as the patrol's calls are (the HUD's call windows), in the way this peer's
## player has not read (a-grito-limpio, Gritos). The informer's warnings and the boatman's hurry come this
## way; nothing else changes.
@rpc("authority", "call_local", "reliable")
func call_out(npc_id: String, state_name: String, index: int) -> void:
	var id := StringName(npc_id)
	var talk := talk_of(id) if _is_from_host() else null
	var body := body_of(id)
	if talk == null or body == null or index < 0 or talk.dialogue == null:
		return
	last_call = &""
	var line := gritos.line(session, talk, StringName(state_name), index)
	if line != null:
		last_call = line.id
		note_call(talk, StringName(state_name), index)
		session.call_shown.emit(body, DeathLines.text(line, CoopSession.locale_of(session)))


## Host, en-la-cosa: `talk`'s person shouted line `index` of `state_name`: whoever is there to read it has heard that
## line, so the talk after it says another one (npcs-dialogue "A shout and the talk after it"). The companions'
## shouts come this way too.
func note_call(talk: NpcTalk, state_name: StringName, index: int) -> void:
	if not session.multiplayer.is_server():
		return
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player != null and not session.off_island(peer_id):
			talk.heard_call(state_name, index, player.get_instance_id())


# --- hearing (the peer that talked) ----------------------------------------------------------------

func _hear(id: StringName, line_ids: PackedStringArray, first: bool) -> void:
	var talk := talk_of(id)
	if talk == null:
		return
	var lines: Array[DialogueLineData] = []
	var ids: Array[StringName] = []
	for line_id: String in line_ids:
		var line := talk.line(StringName(line_id))
		if line != null:
			lines.append(line)
			ids.append(line.id)
			_note_offer(talk, line.id)
	if lines.is_empty():
		return
	last_heard = ids
	# lo-de-la-mano: at every talk, not only the first: a player back on a new connection is met on
	# the host and has an empty list here, and the trade window and the pay prompts read this list.
	_met_here[id] = true
	# te-conozco: this run counts for the next ones.
	var recuerdos := RecuerdosKeeper.of(session)
	if recuerdos != null:
		recuerdos.met(id)
		recuerdos.note_said(ids)
	if first:
		_note_for = id
		var opened: DialogueStateData = talk.entry_of(ids[0])
		_note_state = opened.state if opened != null else &""
	heard.emit(id, ids, first)
	_talking_to = id
	if panel != null and is_instance_valid(panel):
		panel.play(talk.npc, lines, body_of(id))
	else:
		_after_talk()


# lo-que-me-pidieron: a line of a favour's offer was heard, or a reminder of it (all that a player back
# on a new connection hears): the libreta keeps what was asked.
func _note_offer(talk: NpcTalk, line_id: StringName) -> void:
	var entry := talk.entry_of(line_id)
	if entry == null:
		return
	var plain: StringName = inspectors.unwatched(talk.npc.id, entry.state)
	for favour: QuestData in talk.favours:
		if plain in [StringName(NpcTalk.OFFER % favour.id), StringName(NpcTalk.ACTIVE % favour.id)]:
			offers_heard[favour.id] = true


## lo-que-me-pidieron: what the libreta page says this peer's player was asked for (Encargos).
func errand_lines() -> PackedStringArray:
	return Encargos.lines(self, session.body(session.multiplayer.get_unique_id()), _errand_text, CoopSession.locale_of(session))


# The talk is over (the panel closed, or there is no panel): after a first meeting this peer's
# libreta gets its one line about the NPC, picked from the run seed and the player's slot.
func _after_talk() -> void:
	var id: StringName = _note_for
	_note_for = &""
	if id.is_empty():
		return
	var libreta := LibretaKeeper.of(session)
	if libreta == null:
		return
	var pool := DeathLines.from_catalog(GameState.content, StringName(LIBRETA_ID % id))
	if pool.count(LIBRETA_STATE) == 0:
		return
	# otra-vez-en-la-libreta: somebody this peer's player met in an earlier run is not written down as new.
	var known: bool = pool.count(LIBRETA_KNOWN_STATE) > 0 and libreta.perfil != null and Conocidos.of_profile(libreta.perfil).has(id)
	# cuento-completo: what a talk by his boat never told is not written after it.
	# lo-que-se-dice-y-lo-que-hay: neither to whoever knew him before: the page of the usual story is for his traps.
	var met_at := StringName((LIBRETA_KNOWN_AT if known else LIBRETA_MET_AT) % _note_state)
	var apart: bool = pool.count(met_at) > 0
	# la-orilla-del-cangrejo: whoever this run's book has already is not introduced again (his traps, and then a capture
	# that takes the party back to his boat).
	if apart and libreta.book().has_note(StringName(NOTE_KEY % id)):
		return
	var key: String = NOTE_KEY_AT % [id, _note_state] if apart else NOTE_KEY % id
	var found: Array[DialogueLineData] = pool.pool(met_at if apart else (LIBRETA_KNOWN_STATE if known else LIBRETA_STATE))
	var ids: Array[StringName] = []
	for line: DialogueLineData in found:
		ids.append(line.id)
	var own := session.body(session.multiplayer.get_unique_id())
	var slot: int = own.look_slot if own != null else 0
	libreta.note_fresh(StringName(key), ids, func(at: int) -> DialogueLineData: return found[at], travel.run_seed() + slot)


# The talk ran to its last line (not closed early): a role may follow it (the trade panel).
func _talk_finished() -> void:
	var id: StringName = _talking_to
	_talking_to = &""
	if id.is_empty():
		return
	for role: NpcRole in roles:
		role.talk_finished(id)


func _body_name(id: StringName) -> String:
	return BODY_NAME % String(id).capitalize().replace(" ", "")


# The RPC being handled came from the host, or is the host calling itself.
func _is_from_host() -> bool:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender == CoopSession.HOST_ID or (sender == 0 and multiplayer.is_server())
