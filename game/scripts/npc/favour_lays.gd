class_name FavourLays
extends NpcRole
## las-nasas (npcs-dialogue "What a favour lays"): what a spawn rule lays around its NPC for one of
## his favours (NpcSpawnRuleData.lays, lays_for). Host only. The first time that favour is asked on an
## island where the rule stands him (a talk played its offer: NpcTalk's `asked`), and again when that
## island loads anew while the favour is open and was asked, never twice on one load:
## - each ITEM row goes down as pick-ups through the session (every peer and a joiner see them), with
##   the harvest hold of the row's set (CraftingTuning.harvest_hold), on the cells `pick_cells` draws
##   round the NPC's cell;
## - each CREATURE row goes down as the island's creatures (CreatureSpawner.spawn_at), one beside each
##   item laid before it, in laying order (`guard_cells`).
## The draw is seeded by the run seed, the island number, the NPC and the favour (`lay_seed`), so the
## same run lays the same cells. A favour nobody was asked lays nothing, so an island where nobody talks
## to the NPC keeps its loot and creatures as they were. Ramón's four traps on the first reef, two with a
## moray beside them. The same with one player offline.
## lo-que-si-hay: a favour some rule of the NPC lays for, on an island where the rule standing it
## lays nothing for it, is not asked there (`NpcTalk.set_not_here`): Ramón's traps lie on the first
## reef, so on the last cay he does not send anyone after them. And a rule may lay for the talk the NPC
## joins the party with (`JOINED`, asked by the CompanionKeeper): Dayana's aloe, by her camp.
## con-que-cumplir: a row marked `only_short` tops the island up: it lays only what the party and the
## island lack of what is asked (the four nails of the motor's crew, the rag of Dayana's splint), so
## whoever asks can always be answered, and an island that has it already gets nothing more.
## con-quien-hablas: it is laid round his place (NpcKeeper.cell_drawn), whether or not he stepped aside from it
## to be seen, so a run's things lie where they always did.

const NODE_NAME: StringName = &"FavourLays"
## lo-que-si-hay: what a rule names in `lays_for` to lay as its NPC joins the party.
const JOINED: StringName = &"join"
## Mixed into the lay's seed so its dice follow no other system's.
const SALT: int = 0x6e5a5
const HARVEST_TUNING: CraftingTuning = preload("res://resources/crafting_tuning.tres")

# Host: NPC id -> {rule: NpcSpawnRuleData, cell: Vector2i, index: int}, for the NPCs standing on the
# island loaded by a rule that lays something.
var _standing: Dictionary[StringName, Dictionary] = {}
# Host: "npc id|quest id" -> laid on this load of the island.
var _laid: Dictionary[String, bool] = {}
# Host: the instance id of the island the records above belong to.
var _island_id: int = 0


func node_name() -> StringName:
	return NODE_NAME


## Host: NPC `id` stands on `cell` of island `index`. A rule that lays for a favour already asked and
## still open lays again (the island loaded anew).
func npc_placed(id: StringName, index: int, cell: Vector2i) -> void:
	if not is_host():
		return
	_follow_island()
	var npc_talk := keeper.talk_of(id)
	var rule := rule_here(npc_talk.npc if npc_talk != null else null, index)
	if rule == null:
		_standing.erase(id)
		return
	var place: Vector2i = keeper.cell_drawn(id)
	_standing[id] = {"rule": rule, "cell": place if place != NpcPlacement.NO_CELL else cell, "index": index}
	if npc_talk.was_asked(rule.lays_for) and not npc_talk.is_done(rule.lays_for):
		lay(id)


## The favours of `npc` that one of its rules lays for and `rule` (the one standing it, null when that
## one lays nothing) does not.
static func laid_elsewhere(npc: NpcData, rule: NpcSpawnRuleData) -> Array[StringName]:
	var found: Array[StringName] = []
	if npc == null:
		return found
	for each: NpcSpawnRuleData in npc.spawn_rules:
		if each == null or each.lays_for.is_empty() or each.lays.is_empty() or found.has(each.lays_for):
			continue
		if rule == null or rule.lays_for != each.lays_for:
			found.append(each.lays_for)
	return found


## Host: a talk with NPC `id` asked favour `quest_id`; the rule standing him here lays for it.
func favour_asked(id: StringName, quest_id: StringName) -> void:
	if not is_host():
		return
	_follow_island()
	var spot: Dictionary = _standing.get(id, {})
	if spot.is_empty() or (spot["rule"] as NpcSpawnRuleData).lays_for != quest_id:
		return
	var npc_talk := keeper.talk_of(id)
	if npc_talk == null or npc_talk.is_done(quest_id):
		return
	lay(id)


## Host: lays what the rule standing NPC `id` here lays, once a load. Returns what went down:
## {pickups: Array[WorldItem], creatures: Array[Creature]} (both empty when nothing did).
func lay(id: StringName) -> Dictionary:
	var laid: Dictionary = {"pickups": [] as Array[WorldItem], "creatures": [] as Array[Creature]}
	var spot: Dictionary = _standing.get(id, {})
	if spot.is_empty() or keeper.travel.island == null or not is_host():
		return laid
	var rule := spot["rule"] as NpcSpawnRuleData
	var key: String = "%s|%s" % [id, rule.lays_for]
	if _laid.has(key):
		return laid
	_laid[key] = true
	var built: IslandLayout = keeper.travel.island.built
	var anchor: Vector2i = spot["cell"]
	var rng := RandomNumberGenerator.new()
	rng.seed = lay_seed(keeper.travel.run_seed(), spot["index"], id, rule.lays_for)
	var taken: Array[Vector2i] = _taken_cells()
	# cada-cosa-a-mano: a topped-up thing keeps off the ground the button is wanted on for something else.
	var ways: Array[Vector2i] = []
	if rule.lays.any(func(entry: SpawnEntryData) -> bool: return entry != null and entry.only_short):
		ways = keeper.ways_take()
	var items: Array[Vector2i] = []
	var spawner := keeper.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	for entry: SpawnEntryData in rule.lays:
		if entry == null:
			continue
		# A row under a chance of 1 is drawn first (a sure row draws nothing, so it moves no other cell).
		if entry.chance < 1.0 and rng.randf() >= entry.chance:
			continue
		if entry.kind == SpawnEntryData.Kind.ITEM and GameState.content.has_entry(&"items", entry.ref_id):
			var units: int = rng.randi_range(entry.count.x, entry.count.y)
			if entry.only_short:
				units = short_of(id, rule.lays_for, entry.ref_id, units)
				if units <= 0:
					continue
			var per_cell: int = maxi(1, entry.per_cell)
			var closed: Array[Vector2i] = taken.duplicate()
			if entry.only_short:
				closed.append_array(ways)
			var cells: Array[Vector2i] = pick_cells(built, entry, anchor, closed, ceili(float(units) / float(per_cell)), rng)
			for at: int in cells.size():
				cells[at] = NpcPlacement.off_people(built, cells[at], keeper.cells_taken(), closed + cells)
			var hold_s: float = HARVEST_TUNING.harvest_hold(entry.group, entry.ref_id)
			for cell: Vector2i in cells:
				var count: int = mini(per_cell, units)
				units -= count
				var pickup := keeper.session.spawn_pickup(entry.ref_id, count, IslandLayout.cell_center(cell), hold_s)
				if pickup != null:
					(laid["pickups"] as Array[WorldItem]).append(pickup)
			items.append_array(cells)
			taken.append_array(cells)
		elif entry.kind == SpawnEntryData.Kind.CREATURE and spawner != null:
			var data := GameState.content.get_entry(&"creatures", entry.ref_id) as CreatureData
			if data == null:
				continue
			var units: int = rng.randi_range(entry.count.x, entry.count.y)
			var cells: Array[Vector2i] = guard_cells(built, entry, items, taken, units, rng)
			for cell: Vector2i in cells:
				var made := spawner.spawn_at(data, IslandLayout.cell_center(cell))
				if made != null:
					(laid["creatures"] as Array[Creature]).append(made)
			taken.append_array(cells)
	return laid


## con-que-cumplir, host: how many of the `needed` units of `item_id` that favour `quest_id` of NPC `id`
## takes are missing: none when a player can already pay it (a Mecánico for the motor), else what is left
## after what every living player on the island carries and what lies on its ground. What is buried, sold or
## put away in the raft's locker does not count: whoever is asked may not know of it.
func short_of(id: StringName, quest_id: StringName, item_id: StringName, needed: int) -> int:
	var npc_talk := keeper.talk_of(id)
	var favour: QuestData = npc_talk.favour(quest_id) if npc_talk != null else null
	var found: int = 0
	for peer: int in keeper.session.peer_ids():
		var player := keeper.session.body(peer)
		if player == null or player.inventory == null or not CoopSession.is_alive(player) or keeper.session.off_island(peer):
			continue
		if favour != null and npc_talk.payable(player) == favour:
			return 0
		found += player.inventory.count_id(item_id)
	for node: Node in keeper.session.pickups.get_children():
		var pickup := node as WorldItem
		if pickup != null and pickup.item_id == item_id and not pickup.is_queued_for_deletion():
			found += pickup.count
	return maxi(needed - found, 0)


## The seed of a lay: the run, the island number, the NPC and the favour.
static func lay_seed(run_seed: int, index: int, npc_id: StringName, quest_id: StringName) -> int:
	return hash([run_seed, index, String(npc_id), String(quest_id)]) ^ SALT


## `needed` cells of ITEM row `entry` round `anchor` on `built`, drawn with `rng`: cells of its
## `on_terrain` (any walkable ground when it lists none) within `within_tiles` (Chebyshev) of the anchor
## and never the anchor, (con-que-cumplir) that a player on foot reaches from it, beside one of its
## `beside_terrain` when it lists any, `apart_tiles` from each other, never one of `taken`. When fewer
## fit, the draw is made again without the side terrain, then without the spacing; the fullest draw is
## kept (the first that fits).
static func pick_cells(built: IslandLayout, entry: SpawnEntryData, anchor: Vector2i, taken: Array[Vector2i], needed: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	if built == null or entry == null or needed <= 0:
		return best
	var ground: Array[DataEnums.Terrain] = []
	ground.assign(entry.on_terrain if not entry.on_terrain.is_empty() else IslandLayout.WALKABLE)
	var walked: Dictionary[Vector2i, bool] = built.reachable_from(anchor)
	var passes: Array[Dictionary] = [
		{"beside": entry.beside_terrain, "apart": entry.apart_tiles},
		{"beside": [], "apart": entry.apart_tiles},
		{"beside": [], "apart": 0},
	]
	for pass_rules: Dictionary in passes:
		var beside: Array = pass_rules["beside"]
		var apart: int = pass_rules["apart"]
		var candidates: Array[Vector2i] = []
		var reach: int = maxi(0, entry.within_tiles)
		for y: int in range(anchor.y - reach, anchor.y + reach + 1):
			for x: int in range(anchor.x - reach, anchor.x + reach + 1):
				var cell := Vector2i(x, y)
				if cell == anchor or taken.has(cell) or not _ground_is(built, cell, ground):
					continue
				if walked.size() > 1 and not walked.has(cell):
					continue
				if not beside.is_empty() and not _beside(built, cell, beside):
					continue
				candidates.append(cell)
		var chosen: Array[Vector2i] = []
		while chosen.size() < needed and not candidates.is_empty():
			var cell: Vector2i = candidates.pop_at(rng.randi_range(0, candidates.size() - 1))
			chosen.append(cell)
			if apart > 0:
				var kept: Array[Vector2i] = []
				for other: Vector2i in candidates:
					var d: Vector2i = other - cell
					if d.x * d.x + d.y * d.y >= apart * apart:
						kept.append(other)
				candidates = kept
		if chosen.size() > best.size():
			best = chosen
		if best.size() >= needed:
			break
	return best


## The cells of CREATURE row `entry`: one beside each of the first `units` cells of `items`, in order,
## on a cell of its `on_terrain` at exactly `within_tiles` (Chebyshev) from that item, else nearer,
## never the item's own cell, never one of `taken` or of the cells chosen before. None without items.
static func guard_cells(built: IslandLayout, entry: SpawnEntryData, items: Array[Vector2i], taken: Array[Vector2i], units: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var chosen: Array[Vector2i] = []
	if built == null or entry == null:
		return chosen
	var ground: Array[DataEnums.Terrain] = []
	ground.assign(entry.on_terrain if not entry.on_terrain.is_empty() else IslandLayout.WALKABLE)
	for k: int in mini(units, items.size()):
		var item: Vector2i = items[k]
		for reach: int in range(maxi(1, entry.within_tiles), 0, -1):
			var ring: Array[Vector2i] = []
			for y: int in range(item.y - reach, item.y + reach + 1):
				for x: int in range(item.x - reach, item.x + reach + 1):
					var cell := Vector2i(x, y)
					if maxi(absi(cell.x - item.x), absi(cell.y - item.y)) != reach:
						continue
					if taken.has(cell) or items.has(cell) or chosen.has(cell) or not _ground_is(built, cell, ground):
						continue
					ring.append(cell)
			if not ring.is_empty():
				chosen.append(ring[rng.randi_range(0, ring.size() - 1)])
				break
	return chosen


# Whether `cell` is on `built`'s map and its ground is one of `ground`.
static func _ground_is(built: IslandLayout, cell: Vector2i, ground: Array[DataEnums.Terrain]) -> bool:
	return built.terrain.cells.has(cell) and ground.has(built.terrain.cells[cell])


# Whether a 4-neighbour of `cell` is one of `sides`.
static func _beside(built: IslandLayout, cell: Vector2i, sides: Array) -> bool:
	for step: Vector2i in IslandLayout.STEPS:
		var next: Vector2i = cell + step
		if built.terrain.cells.has(next) and sides.has(built.terrain.cells[next]):
			return true
	return false


## Every peer: the rule that stands `npc` on the island loaded, as island number `index`, when it lays
## something; else null.
func rule_here(npc: NpcData, index: int) -> NpcSpawnRuleData:
	if npc == null or keeper.travel.island == null:
		return null
	var routes := keeper.session.get_node_or_null(^"Routes") as IslandRoutes
	var offered: Array[StringName] = []
	if routes != null:
		for route: RouteData in routes.offered:
			offered.append(route.id)
	var island_id: StringName = IslandSource.source_id(keeper.travel.island.layout)
	var rule := NpcPlacement.rule_for(npc, island_id, index, offered)
	if rule == null or rule.lays_for.is_empty() or rule.lays.is_empty():
		return null
	return rule


# A new island (or a new load of the same one) forgets what stood and what was laid on the last.
func _follow_island() -> void:
	var island_id: int = keeper.travel.island.get_instance_id() if keeper.travel.island != null else 0
	if island_id != _island_id:
		_island_id = island_id
		_standing.clear()
		_laid.clear()


# The cells nothing may be laid on: every NPC's place and every interactable's in the session (pick-ups,
# structures, carriers, palms). Where the NPCs do stand is looked at once the dice are cast (`lay`).
func _taken_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = keeper.cells_drawn()
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if node is Node2D and keeper.session.is_ancestor_of(node) and (node.get_parent() is not NpcBody or node is BalserosPile):
			var cell: Vector2i = CreatureNav.cell_of((node as Node2D).global_position)
			if not cells.has(cell):
				cells.append(cell)
	return cells
