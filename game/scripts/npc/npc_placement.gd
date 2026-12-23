class_name NpcPlacement
extends RefCounted
## Where a standing NPC goes on an island (first-voices "Ramón on the first reef"). Pure: the
## same island and rule give the same cell on every call, so the host can ask again after a
## restart. Nothing here knows where a POI was put: it reads the generated island's POI records
## ({id, anchor}), so moving a POI moves the NPC with it.

## Ground an NPC stands on: dry, and walkable.
## el-manglar: the hardwood hammock is dry ground; nobody stands in the mangrove's roots unless a rule
## names them (el-escondite, HIDING). la-piedra: the cliff tops are dry rock. la-boya: so is the
## buoy's steel deck (Ramón waits there).
const DRY: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.ROCK,
	DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CLIFF, DataEnums.Terrain.STEEL_DECK,
]
## el-escondite: ground an NPC stands on only when its rule names it (`stand_terrains`): the
## mangrove's roots, where El Chino hides from the launch. A rule that names no terrain keeps to DRY.
const HIDING: Array[DataEnums.Terrain] = [DataEnums.Terrain.MANGROVE]
const NO_CELL: Vector2i = Vector2i(-1, -1)
## Beside a POI: at least this many cells from its anchor.
const POI_GAP: int = 1
## Beside the landing (no POI): far enough that nobody lands on the NPC.
const LANDING_GAP: int = 3
## a-la-medida: how many rows behind a roof its building hides a person in, and how many cells past
## each side of the roof its eaves reach.
const HIDDEN_ROWS: int = 4
const HIDDEN_SIDE: int = 1
## How far a building's roofed cells lie from its place's anchor.
const ROOF_REACH: int = 1
## la-gente-del-cayo: hex digits of the roll's hash.
const ROLL_DIGITS: int = 12

# la-gente-del-cayo, tests: NPC id -> whether its rolled rule passes, whatever the seed; and whether
# every rolled rule not pinned fails (the GUT hook: most suites count what stands on a drawn island).
static var _pinned: Dictionary[StringName, bool] = {}
static var _held_off: bool = false


## la-gente-del-cayo (npcs-dialogue "A rolled chance"): whether NPC `id`, by `rule`, stands on island
## number `index` of run `run_seed`. A rule that is not `rolled` always does; a rolled one is a draw
## from sha256("<run seed>|<npc id>|stands|<index>") against its chance, the same on every ask, so an
## island loading anew keeps its people. Only the host asks.
static func rolls_in(id: StringName, rule: NpcSpawnRuleData, run_seed: int, index: int) -> bool:
	if rule == null or not rule.rolled:
		return rule != null
	if _pinned.has(id):
		return _pinned[id]
	if _held_off:
		return false
	var digest: String = ("%d|%s|stands|%d" % [run_seed, id, index]).sha256_text()
	return float(digest.substr(0, ROLL_DIGITS).hex_to_int()) / pow(16.0, ROLL_DIGITS) < clampf(rule.chance, 0.0, 1.0)


## A test holds NPC `id`'s roll at `stands`.
static func pin(id: StringName, stands: bool) -> void:
	_pinned[id] = stands


## A test asks the natural roll again.
static func unpin_all() -> void:
	_pinned.clear()
	_held_off = false


## Tests: nobody with a rolled chance stands unless pinned.
static func hold_off() -> void:
	_pinned.clear()
	_held_off = true


## The first rule of `npc` that lets it stand on island number `index` of chain (or layout)
## `island_id`, or null: an ON_GENERATE rule whose island range holds `index` and whose chains or
## handmade islands (la-caleta: `layout_ids`; when it names any) include the island's, and whose route (papo: `route_id`, when it names one)
## is among `offered_routes`, the routes the island offers. Chance and conditions are not rolled in
## v1: a rule that matches always places. (la-gente-del-cayo: a `rolled` rule's chance is asked apart, `rolls_in`.) la-foto: a `last_island` rule holds only on the journey's
## last island.
static func rule_for(npc: NpcData, island_id: StringName, index: int, offered_routes: Array[StringName] = []) -> NpcSpawnRuleData:
	if npc == null or npc.presence != NpcData.Presence.STANDING:
		return null
	for rule: NpcSpawnRuleData in npc.spawn_rules:
		if rule == null or rule.timing != NpcSpawnRuleData.Timing.ON_GENERATE:
			continue
		if index < rule.min_island or (rule.max_island > 0 and index > rule.max_island):
			continue
		if rule.last_island and not Journey.is_last(index):
			continue
		# la-caleta: a handmade island may be named instead (`layout_ids`); either list naming it holds.
		var named: bool = rule.chain_ids.has(island_id) or rule.layout_ids.has(island_id)
		if not (rule.chain_ids.is_empty() and rule.layout_ids.is_empty()) and not named:
			continue
		if not rule.route_id.is_empty() and not offered_routes.has(rule.route_id):
			continue
		return rule
	return null


## The anchor of the POI `poi_id` among `pois` ({id, anchor} records), or NO_CELL.
static func anchor_of(pois: Array[Dictionary], poi_id: StringName) -> Vector2i:
	if poi_id.is_empty():
		return NO_CELL
	for poi: Dictionary in pois:
		if poi.get("id") == poi_id and poi.get("anchor") is Vector2i:
			return poi["anchor"]
	return NO_CELL


## The cell an NPC stands on: the free dry cell a player can walk to from the landing that is
## nearest `anchor` (beside it, never on it); with no anchor, the nearest one a few cells from the
## landing. Ties go to the upper, then the left cell. NO_CELL when the island has no such cell.
## `occupied`: cells other NPCs of the island already stand on, which are never chosen.
## `terrains` (el-chino): when it names any, only cells of those terrains are chosen; el-escondite:
## those may be the roots (HIDING), which no rule that names no terrain ever stands on.
## `people` and `apart` (cada-uno-en-su-lao): the nearest such cell at least `apart` tiles from every one
## of `people`; where the island has none, the nearest whoever is near it.
static func cell_for(built: IslandLayout, anchor: Vector2i = NO_CELL, occupied: Array[Vector2i] = [], terrains: Array[DataEnums.Terrain] = [], people: Array[Vector2i] = [], apart: int = 0) -> Vector2i:
	var landings: Array[Vector2i] = built.landing_cells()
	if landings.is_empty():
		return NO_CELL
	var by_poi: bool = anchor != NO_CELL
	var goal: Vector2i = anchor if by_poi else landings[0]
	var gap: int = POI_GAP if by_poi else LANDING_GAP
	var taken: Dictionary[Vector2i, bool] = _taken(built)
	for cell: Vector2i in occupied:
		taken[cell] = true
	var best: Vector2i = NO_CELL
	var best_distance: int = -1
	var best_alone: bool = false
	for cell: Vector2i in built.reachable_from(landings[0]):
		var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
		if taken.has(cell) or not stands_on(ground, terrains):
			continue
		var offset: Vector2i = cell - goal
		var distance: int = offset.x * offset.x + offset.y * offset.y
		if distance < gap * gap:
			continue
		var alone: bool = _alone(cell, people, apart)
		if best_alone and not alone:
			continue
		if best_distance < 0 or alone != best_alone or distance < best_distance or (distance == best_distance and _before(cell, best)):
			best = cell
			best_distance = distance
			best_alone = alone
	return best


# cada-uno-en-su-lao: whether `cell` is at least `apart` tiles from everyone in `people`.
static func _alone(cell: Vector2i, people: Array[Vector2i], apart: int) -> bool:
	for other: Vector2i in people:
		if cell.distance_squared_to(other) < apart * apart:
			return false
	return true


## The free dry cells of `built` a player can walk to from the landing, less `occupied`, upper
## rows first, then left to right: where a role may put a pick-up, a box or a sign.
static func free_cells(built: IslandLayout, occupied: Array[Vector2i] = []) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var landings: Array[Vector2i] = built.landing_cells()
	if landings.is_empty():
		return cells
	var taken: Dictionary[Vector2i, bool] = _taken(built)
	for cell: Vector2i in occupied:
		taken[cell] = true
	for cell: Vector2i in built.reachable_from(landings[0]):
		if not taken.has(cell) and DRY.has(built.terrain.terrain_at(cell)):
			cells.append(cell)
	cells.sort_custom(_before)
	return cells


## Whether an NPC whose rule names `terrains` may stand on `ground`: dry ground when it names none;
## else one of them, dry or (el-escondite) the roots.
static func stands_on(ground: DataEnums.Terrain, terrains: Array[DataEnums.Terrain] = []) -> bool:
	if terrains.is_empty():
		return DRY.has(ground)
	return terrains.has(ground) and (DRY.has(ground) or HIDING.has(ground))


static func _before(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


# The cells something else stands on: the landing, the palms, the pick-ups, the bench, the raft
# site, the hut, the water, the signs and the chest. el-varadero: and the scenery (decor), so an NPC
# by a starter POI, Papo at the haul-out, stands beside it and never on its rollers. a-la-medida: and
# the ground a building hides, so who lives in a house is met on its porch and not behind its wall.
static func _taken(built: IslandLayout) -> Dictionary[Vector2i, bool]:
	var taken: Dictionary[Vector2i, bool] = {}
	for group: Array[Vector2i] in [built.landing_cells(), built.palms, built.hut_cells, built.drink_spots, built.tide_pools]:
		for cell: Vector2i in group:
			taken[cell] = true
	for cell: Vector2i in [built.workbench, built.raft_site, built.chest, built.solo_spawn]:
		taken[cell] = true
	for record: Dictionary in built.pickups + built.signs + built.decor:
		taken[record["cell"]] = true
	for cell: Vector2i in hidden_cells(built):
		taken[cell] = true
	return taken


## a-la-medida (art-pass "Nobody is lost behind a building"): the cells behind the island's buildings,
## which their walls and roofs hide: HIDDEN_ROWS rows up from each roof's back row, and a cell past
## each side, where the eaves reach; a-la-vista: or as many as the building's place says it hides
## (PoiData.hides: the hotel). The roofed cells themselves are never among them.
static func hidden_cells(built: IslandLayout) -> Array[Vector2i]:
	var hidden: Dictionary[Vector2i, bool] = {}
	var bigger: Dictionary[Vector2i, Vector2i] = _bigger(built)
	for roofed: Vector2i in built.shelter_cells:
		if built.shelter_cells.has(roofed + Vector2i.UP):
			continue
		var reach := Vector2i(HIDDEN_SIDE, HIDDEN_ROWS)
		for anchor: Vector2i in bigger:
			if maxi(absi(roofed.x - anchor.x), absi(roofed.y - anchor.y)) <= ROOF_REACH:
				reach = bigger[anchor]
		for up: int in range(1, reach.y + 1):
			for side: int in range(-reach.x, reach.x + 1):
				var cell: Vector2i = roofed + Vector2i(side, -up)
				if not built.shelter_cells.has(cell):
					hidden[cell] = true
	return hidden.keys()


# The places of the island whose building hides more than a house does: anchor -> its reach.
static func _bigger(built: IslandLayout) -> Dictionary[Vector2i, Vector2i]:
	var found: Dictionary[Vector2i, Vector2i] = {}
	for id: StringName in built.poi_cells:
		var poi := GameState.content.get_entry(&"pois", id) as PoiData
		if poi != null and poi.hides != Vector2i.ZERO:
			found[built.poi_cells[id]] = poi.hides
	return found
