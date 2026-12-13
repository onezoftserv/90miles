class_name FoundPages
extends Node
## Lays the run's found texts on the ground (recetas-de-oficio "A found page"). A child named
## FoundPages of the run's IslandTravel; only the host acts. Each time an island loads, every page
## of the table whose point of interest stands on that island, and that has not yet been laid on
## its `islands_per_run` islands, is laid as a pick-up on the free dry cell nearest that point's
## anchor (NpcPlacement's rule, so it is never in the water or under a palm). The pick-up is an
## ordinary one: the session's spawner shows it to every peer and a joiner. An island that loads
## again (a restart after a capture) gets its page again. The island generator is not touched, so
## no island changes shape or loot. Nothing is kept between runs; the same with one player offline.
## tania: while a companion who finds texts travels with the party (her TEXT_FIND_RATE x2), each
## page is laid on that many times its islands (rounded up): a page of one island goes on two.

const NODE_NAME: StringName = &"FoundPages"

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
	var used: Array[Vector2i] = []
	var rate: float = find_rate()
	for page: FoundPage in table.pages:
		if page == null or not GameState.content.has_entry(&"items", page.item_id):
			continue
		var islands: Array = _laid_on.get(page.item_id, [])
		if not islands.has(index) and islands.size() >= islands_for(page, rate):
			continue
		var anchor: Vector2i = NpcPlacement.anchor_of(pois, page.poi_id)
		if anchor == NpcPlacement.NO_CELL:
			continue
		var cell: Vector2i = NpcPlacement.cell_for(travel.island.built, anchor, used)
		if cell == NpcPlacement.NO_CELL:
			continue
		var pickup := session.spawn_pickup(page.item_id, 1, IslandLayout.cell_center(cell))
		if pickup == null:
			continue
		used.append(cell)
		if not islands.has(index):
			islands.append(index)
		_laid_on[page.item_id] = islands
		laid.append(pickup)
	return laid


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


# The points of interest of the island the host is on: a chain's generated island keeps them; a
# handmade layout has none.
func _pois(island_id: StringName, index: int) -> Array[Dictionary]:
	var chain: ChainData = travel.chain_overrides.get(island_id, GameState.content.get_entry(&"chains", island_id) as ChainData)
	if chain == null or GameState.content.get_entry(&"islands", island_id) != null:
		return []
	return IslandSource.generated_island(chain, index, travel.run_seed(), GameState.content).pois
