class_name RumboKeeper
extends Node
## los-rumbos (endings-progression "Run structure"): the keeper of the party's heading on the island
## it is on. When a fork lies ahead (IslandTravel.fork_ahead) it puts the arrow post (RumboPost) in the
## session beside the raft site, at the same path and cell on every peer, and keeps the post's look:
## the heading, its place among the offers and whether it holds. On the host a hold at the post turns
## the heading (IslandTravel.turn_heading). seguir-la-aguja: the post also stands while the party
## carries both secret pieces, and its first choice is then the needle (IslandTravel.choice_ahead);
## as that can start or stop mid-island, every peer looks again every CHECK_S seconds. It reads the travel keeper's state, which every peer
## keeps, so it sends nothing of its own; with exactly 1 player, offline, it is the same keeper.

const NODE_NAME: StringName = &"Rumbos"
const NO_CELL: Vector2i = Vector2i(-1, -1)
## The post stands at least this many cells from the raft site and as near as that allows.
const SITE_GAP: int = 3
## la-flecha-aparte: and this many from every cell the raft is drawn over, so it never stands up through her deck
## and whoever is aboard has her under the button and not the post (InteractionPicker.REACH_PX is less).
const RAFT_GAP: int = 2
const EDGES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## seguir-la-aguja: seconds between looks at whether the choices ahead changed (a piece picked up or
## dropped changes them with no signal of the travel keeper).
const CHECK_S: float = 0.5

var travel: IslandTravel
var session: CoopSession

var _check_left_s: float = CHECK_S
var _choices_seen: Array[StringName] = []
# al-pie-de-la-flecha: the post's cell on `_post_on` (it walks the whole island to find it).
var _post_on: IslandLayout = null
var _post_cell: Vector2i = NO_CELL


## Makes the keeper of `to`'s run and puts the post on the island it is on, when a fork lies ahead.
static func attach(to: IslandTravel) -> RumboKeeper:
	var keeper := RumboKeeper.new()
	keeper.name = NODE_NAME
	keeper.travel = to
	keeper.session = to.session
	to.add_child(keeper)
	to.island_loaded.connect(keeper._on_island_loaded)
	to.heading_changed.connect(keeper._on_heading_changed)
	to.heading_held.connect(keeper._on_heading_held)
	keeper.refresh()
	return keeper


## The keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> RumboKeeper:
	var keeper_travel := IslandTravel.of(of_session) if of_session != null else null
	if keeper_travel == null:
		return null
	return keeper_travel.get_node_or_null(NodePath(NODE_NAME)) as RumboKeeper


## The cell the post stands on for the island `on` is on: the free dry cell nearest the raft site
## (the solo spawn, else the landing, on an island with none) at least SITE_GAP cells from it, RAFT_GAP
## from the raft as she is drawn there and with no water beside it (where no cell is all three, one clear
## of the raft, else any), ties to the upper, then the left cell; NO_CELL with no fork ahead or no such cell. Pure: every peer
## (and the NPC keeper, which never stands anyone there) gets the same cell.
static func cell_on(on: IslandTravel) -> Vector2i:
	if on == null or on.island == null or on.island.built == null or not on.choice_ahead():
		return NO_CELL
	return cell_near_site(on.island.built)


## The post's cell on `built` whatever lies ahead (see `cell_on`).
static func cell_near_site(built: IslandLayout) -> Vector2i:
	var goal: Vector2i = built.raft_site
	if goal.x < 0:
		goal = built.solo_spawn
	if goal.x < 0:
		var landings: Array[Vector2i] = built.landing_cells()
		if landings.is_empty():
			return NO_CELL
		goal = landings[0]
	var by_raft: Dictionary[Vector2i, bool] = {}
	for under: Vector2i in RaftBed.under(built.terrain, built.raft_site):
		for x: int in range(1 - RAFT_GAP, RAFT_GAP):
			for y: int in range(1 - RAFT_GAP, RAFT_GAP):
				by_raft[under + Vector2i(x, y)] = true
	var best: Vector2i = NO_CELL
	var best_distance: int = -1
	var best_fault: int = 0
	# free_cells lists upper rows first, then left to right, so the first of equals wins.
	for cell: Vector2i in NpcPlacement.free_cells(built):
		var offset: Vector2i = cell - goal
		var distance: int = offset.x * offset.x + offset.y * offset.y
		if distance < SITE_GAP * SITE_GAP:
			continue
		# On the water's edge it takes the beach in front of a boat, which nobody could then hail with dry feet.
		var fault: int = 2 if by_raft.has(cell) else 0
		for step: Vector2i in EDGES:
			if TerrainQuery.is_water(built.terrain.terrain_at(cell + step)):
				fault += 1
				break
		if best_distance < 0 or fault < best_fault or (fault == best_fault and distance < best_distance):
			best = cell
			best_distance = distance
			best_fault = fault
	return best


## al-pie-de-la-flecha: where a thing that would come to rest at `at` lies instead: beside the arrow post's
## cell and never on it, where it took the post's press until somebody carried it off. Anywhere else, `at`.
func clear_of_post(at: Vector2) -> Vector2:
	if travel == null or travel.island == null or travel.island.built == null:
		return at
	var built: IslandLayout = travel.island.built
	if built != _post_on:
		_post_on = built
		_post_cell = cell_near_site(built)
	if _post_cell == NO_CELL or CreatureNav.cell_of(at) != _post_cell:
		return at
	var beside: Vector2i = cell_beside(built, _post_cell)
	return IslandLayout.cell_center(beside) if beside != NO_CELL else at


## la-flecha-aparte: where a fixed thing drawn on `cell` of `built` lies: there, or when that is the post's cell on
## the nearest of `free` (the cells it may lie on) that is not, since one of the two would never have its press.
## Asked after an island's draws, so nothing else of it moves. Pure: every peer gets the same.
static func off_post(built: IslandLayout, cell: Vector2i, free: Array[Vector2i]) -> Vector2i:
	if cell == NO_CELL or cell != cell_near_site(built):
		return cell
	var best: Vector2i = cell
	for other: Vector2i in free:
		if other != cell and (best == cell or (other - cell).length_squared() < (best - cell).length_squared()):
			best = other
	return best


## The dry cell beside `cell` of `built` nearest to it with nothing standing on it, or NO_CELL. Pure.
static func cell_beside(built: IslandLayout, cell: Vector2i) -> Vector2i:
	var best: Vector2i = NO_CELL
	for other: Vector2i in NpcPlacement.free_cells(built):
		if other != cell and (other - cell).length_squared() <= 2 and (best == NO_CELL or (other - cell).length_squared() < (best - cell).length_squared()):
			best = other
	return best


## The post on the island the party is on, or null (no fork ahead).
func post() -> RumboPost:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(RumboPost.NODE_NAME)) as RumboPost


## Every peer: the post stands while a fork lies ahead, showing the heading as this peer holds it,
## and goes when none does (a joiner that learnt the run seed late, a fixture's last island).
func refresh() -> void:
	if travel == null or session == null or not is_instance_valid(session):
		return
	var cell: Vector2i = cell_on(travel)
	var standing := post()
	if cell == NO_CELL:
		if standing != null:
			session.remove_child(standing)
			standing.queue_free()
		return
	if standing == null:
		standing = RumboPost.new()
		session.add_child(standing)
		if session.multiplayer.is_server():
			standing.interacted.connect(_on_post_used)
	standing.position = IslandLayout.cell_center(cell)
	var heading: StringName = travel.departure_choice()
	standing.show_heading(heading, maxi(0, travel.departure_choices().find(heading)), travel.heading_locked())


func _process(delta: float) -> void:
	_check_left_s -= delta
	if _check_left_s > 0.0 or travel == null:
		return
	_check_left_s = CHECK_S
	var choices: Array[StringName] = travel.departure_choices()
	if choices != _choices_seen:
		_choices_seen = choices
		refresh()


func _on_island_loaded(_loaded: SandbarIsland) -> void:
	refresh()


func _on_heading_changed(_index: int, _island_id: StringName, _by_peer: int) -> void:
	refresh()


func _on_heading_held() -> void:
	refresh()


# Host: a player finished the hold at the post. The turn is refused once a crossing has left.
func _on_post_used(by: Node) -> void:
	travel.turn_heading(session.peer_of(by as PlayerBody))
