class_name FoundPages
extends Node
## Lays the run's found texts on the ground (recetas-de-oficio "A found page"). A child named
## FoundPages of the run's IslandTravel; only the host acts. Each time an island loads, every page
## of the table whose point of interest stands on that island, and that has not yet been laid on
## its `islands_per_run` islands, is laid as a pick-up on the free dry cell nearest that point's
## anchor (NpcPlacement's rule, so it is never in the water or under a palm; `page_cell`: on the mangrove's
## roots when no dry ground is near). The pick-up is an
## ordinary one: the session's spawner shows it to every peer and a joiner. An island that loads
## again (a restart after a capture) gets its page again. The island generator is not touched, so
## no island changes shape or loot. Nothing is kept between runs; the same with one player offline.
## tania: while a companion who finds texts travels with the party (her TEXT_FIND_RATE x2), each
## page is laid on that many times its islands (rounded up): a page of one island goes on two.
## la-foto: a page may wait for a later island (`from_island`) and stay a one-off that no companion
## multiplies (`scaled_by_finds`); rows that lay one item share its islands, and one load lays an
## item once (Ramón's photo beside the son's raft or, failing that, an empty raft, from island 4).
## los-encargos: a page with a `while_flag` is laid only while the run has that flag (Yunior's errands
## while he travels with the party); an island that loads without it neither gets it nor counts. The
## NPC keeper attaches first, so a companion left behind or lost at this load has already cleared its
## flag.
## el-diario-y-el-sobre: a page with a chance below 1 is laid on an island only when that island's
## roll comes up (`comes_up`: the run seed, the item, the point of interest and the island), so the
## envelope lies beside the keeper's house or the mangrove's old camp 40% each, once a run at most.
## la-luz-de-caridad: a page with a `variant_id` is laid only on an island that is that variant of its
## chain (the dark lighthouse's list and letter).
## los-papeles-que-faltan: a page keeps a cell away from whoever stands by the same point of interest
## (Ramón by his traps and his libreta), or its prompt would hide theirs. con-quien-hablas: it lies where it
## would if they stood right at it, and only moves when they stepped onto it.
## con-que-cumplir: nor does one lie on another pick-up.
## el-ahogado: an item laid leaves the run flag `found_page:<item>` (`flag_of`), and one whose flag something
## else set (the drowned man, who had the watch on him) is laid by no page.

const NODE_NAME: StringName = &"FoundPages"
## The run flag of an item the run has given out, by item id.
const FLAG_FORMAT: String = "found_page:%s"
## NpcBody.GROUP, by name.
const PEOPLE_GROUP: StringName = &"npcs"
## Cells kept free around a standing person.
const PEOPLE_GAP: int = 1
## el-menu-en-la-lancha: dry ground this near its point of interest is beside it.
const NEAR_TILES: int = 3

var travel: IslandTravel
var session: CoopSession
var table: FoundPageTable = null
# Item id -> the island indices it was laid on this run.
var _laid_on: Dictionary[StringName, Array] = {}


## Makes the layer of `to`'s run and, on the host, lays the pages of the island it is on.
static func attach(to: IslandTravel) -> FoundPages:
	var pages := FoundPages.new()
	pages.name = NODE_NAME
	pages.travel = to
	pages.session = to.session
	pages.table = FoundPageTable.standard()
	to.add_child(pages)
	to.island_loaded.connect(pages._on_island_loaded)
	pages.lay()
	return pages


## The layer of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> FoundPages:
	var page_travel := IslandTravel.of(of_session) if of_session != null else null
	if page_travel == null:
		return null
	return page_travel.get_node_or_null(NodePath(NODE_NAME)) as FoundPages


func _on_island_loaded(_loaded: SandbarIsland) -> void:
	lay()


## Host: lays every page this island is due. Returns the pick-ups laid now.
func lay() -> Array[WorldItem]:
	var laid: Array[WorldItem] = []
	if table == null or session == null or not session.multiplayer.is_server() or travel.island == null:
		return laid
	var index: int = travel.history.current_index()
	var pois: Array[Dictionary] = _pois(IslandSource.source_id(travel.island.layout), index)
	# con-que-cumplir: nor on top of something that lies there already (the last bar is small).
	var used: Array[Vector2i] = _beside_people(true) + RouteFinds.lying_cells(session)
	var people: Array[Vector2i] = _beside_people(false)
	var rate: float = find_rate()
	var ground: Array[Vector2i] = []
	# la-foto: an item two rows lay (the photo beside either raft) goes down once per load.
	var laid_now: Dictionary[StringName, bool] = {}
	for page: FoundPage in table.pages:
		if page == null or laid_now.has(page.item_id) or not GameState.content.has_entry(&"items", page.item_id):
			continue
		if not waits_over(page):
			continue
		# la-luz-de-caridad: a page of one chain variant lies on no other island.
		if not page.variant_id.is_empty() and page.variant_id != ChainVariants.variant_id(travel.island.layout):
			continue
		var islands: Array = _laid_on.get(page.item_id, [])
		if islands.is_empty() and session.run_record.has_flag(flag_of(page.item_id)):
			continue
		if not due(page, index, islands, rate):
			continue
		# el-diario-y-el-sobre: a page with odds lies only where the island's roll comes up.
		if not comes_up(page, travel.run_seed(), index):
			continue
		var anchor: Vector2i = NpcPlacement.anchor_of(pois, page.poi_id)
		if anchor == NpcPlacement.NO_CELL:
			continue
		if ground.is_empty():
			ground = NpcPlacement.standing_ground(travel.island.built)
		var cell: Vector2i = page_cell(travel.island.built, anchor, used, ground)
		if people.has(cell):
			cell = page_cell(travel.island.built, anchor, used + people, ground)
		if cell == NpcPlacement.NO_CELL:
			continue
		var pickup := session.spawn_pickup(page.item_id, 1, IslandLayout.cell_center(cell))
		if pickup == null:
			continue
		used.append(cell)
		laid_now[page.item_id] = true
		if not islands.has(index):
			islands.append(index)
		_laid_on[page.item_id] = islands
		session.run_record.set_flag(flag_of(page.item_id))
		laid.append(pickup)
	return laid


## el-menu-en-la-lancha (crafting-inventory "A page among the roots"): the cell a page of the point at
## `anchor` lies on, none of `used`: the free dry cell nearest it; when that one is more than NEAR_TILES
## off, the nearest free cell of dry ground or mangrove roots (the tour boat went down among them, and
## its menu lay on a beach up to 46 tiles away). `ground`: `NpcPlacement.standing_ground`, for many pages.
static func page_cell(built: IslandLayout, anchor: Vector2i, used: Array[Vector2i] = [], ground: Array[Vector2i] = []) -> Vector2i:
	var dry: Vector2i = NpcPlacement.cell_for(built, anchor, used, [], [], 0, {}, ground)
	if dry != NpcPlacement.NO_CELL and maxi(absi(dry.x - anchor.x), absi(dry.y - anchor.y)) <= NEAR_TILES:
		return dry
	var dry_or_roots: Array[DataEnums.Terrain] = []
	dry_or_roots.assign(NpcPlacement.DRY + NpcPlacement.HIDING)
	return NpcPlacement.cell_for(built, anchor, used, dry_or_roots, [], 0, {}, ground)


## con-quien-hablas: where the pages of the points `pois` go on island `index` of run `run_seed`, when its
## people stand at the places `drawn`: a cell for each that may come up there, whether or not the run still has
## it to give. Whoever steps aside keeps off them, and so does a camp, so a page lies where it always did.
## `ground`: the island's `NpcPlacement.standing_ground`.
static func cells_by(built: IslandLayout, pois: Array[Dictionary], drawn: Array[Vector2i], run_seed: int, index: int, variant_id: StringName, ground: Array[Vector2i] = []) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var used: Array[Vector2i] = IslandLayout.with_round(drawn, PEOPLE_GAP)
	var seen: Dictionary[StringName, bool] = {}
	for page: FoundPage in FoundPageTable.standard().pages:
		if page == null or seen.has(page.item_id) or index < page.from_island or not comes_up(page, run_seed, index):
			continue
		if not page.variant_id.is_empty() and page.variant_id != variant_id:
			continue
		var anchor: Vector2i = NpcPlacement.anchor_of(pois, page.poi_id)
		if anchor == NpcPlacement.NO_CELL:
			continue
		var cell: Vector2i = page_cell(built, anchor, used, ground)
		if cell != NpcPlacement.NO_CELL:
			seen[page.item_id] = true
			cells.append(cell)
			used.append(cell)
	return cells


## The run flag that says the run has given out `item_id`.
static func flag_of(item_id: StringName) -> StringName:
	return StringName(FLAG_FORMAT % item_id)


## la-foto: whether `page` is due on island `index` of a run whose earlier loads laid its item on
## `laid_islands`, at find rate `rate`: never before its `from_island`; again on an island it was laid
## on (a reload); else while its item lies on fewer islands than `islands_for` allows, at rate 1 for a
## one-off that no companion multiplies.
static func due(page: FoundPage, index: int, laid_islands: Array, rate: float) -> bool:
	if page == null or index < page.from_island:
		return false
	if laid_islands.has(index):
		return true
	return laid_islands.size() < islands_for(page, rate if page.scaled_by_finds else 1.0)


## el-diario-y-el-sobre: whether `page` comes up on island `index` of the run with seed `run_seed`:
## always at chance 1, never at 0; else one roll of the run seed, the page's item and point of
## interest and the island, the same on every load and apart from every other dice stream.
static func comes_up(page: FoundPage, run_seed: int, index: int) -> bool:
	if page == null or page.chance <= 0.0:
		return false
	if page.chance >= 1.0:
		return true
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run_seed, String(page.item_id), String(page.poi_id), index])
	return rng.randf() < page.chance


## los-encargos: whether `page` may be laid now: it waits for no flag, or the host's run has it.
func waits_over(page: FoundPage) -> bool:
	return page.while_flag.is_empty() or (session != null and session.run_record.has_flag(page.while_flag))


## How many islands of a run get `page` at find rate `rate`: its own count times the rate, rounded up.
static func islands_for(page: FoundPage, rate: float) -> int:
	return ceili(float(page.islands_per_run) * maxf(rate, 1.0) - 0.0001)


## tania: the party's TEXT_FIND_RATE, from the run's companion keeper (found by its group, so this
## layer loads nothing of the run's NPCs); 1 with none.
func find_rate() -> float:
	if session == null or not session.is_inside_tree():
		return 1.0
	for node: Node in session.get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer == session.multiplayer and not node.is_queued_for_deletion() and node.has_method(&"party_factor"):
			return float(node.call(&"party_factor", ModifierData.Stat.TEXT_FIND_RATE))
	return 1.0


# The cells the island's standing people are on and the ones around each: no page lies there. Found by
# their group, so this layer loads nothing of the run's NPCs. con-quien-hablas: `drawn`: the places they
# stand by (NpcKeeper.cells_drawn, asked by name), which a page goes by first, and not where they stepped to.
func _beside_people(drawn: bool) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if drawn:
		for node: Node in travel.get_children():
			if node.has_method(&"cells_drawn"):
				cells.assign(node.call(&"cells_drawn"))
	else:
		for node: Node in get_tree().get_nodes_in_group(PEOPLE_GROUP):
			var body := node as Node2D
			if body != null and not body.is_queued_for_deletion() and body.multiplayer == session.multiplayer:
				cells.append(Vector2i((body.position / float(IslandLayout.TILE)).floor()))
	return IslandLayout.with_round(cells, PEOPLE_GAP)


# The points of interest of the island the host is on: a chain's generated island keeps them; a
# handmade layout has none.
func _pois(island_id: StringName, index: int) -> Array[Dictionary]:
	var chain: ChainData = travel.chain_overrides.get(island_id, GameState.content.get_entry(&"chains", island_id) as ChainData)
	if chain == null or GameState.content.get_entry(&"islands", island_id) != null:
		return []
	return IslandSource.generated_island(chain, index, travel.run_seed(), GameState.content).pois
