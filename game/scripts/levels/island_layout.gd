class_name IslandLayout
extends RefCounted
## Reads an IslandLayoutData into a GridTerrain and lists of placements (island-generation
## "Handmade sandbar"). Pure: no scene, so tests and the island scene share one reading.
## los-que-se-quedan: terrain a fitting may stand on beside a house (`is_open_ground`).
const OPEN_GROUND: Array[int] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB]
## el-palo-a-la-vista: how long the raft is drawn, in tiles.
const RAFT_TILES: int = 4
## ultima-vuelta: how many steps away at most a find is laid that would lie in the raft's site.
const BESIDE_STEPS: int = 12

## bajo-techo (survival-meters "The inside of a building is data"): a house's size on the ground behind its
## roof, which every picture of one keeps: its wall and roof rise over HOUSE_ROWS rows behind the roof's back
## row, and its eaves reach HOUSE_SIDE cells past each side of a roof HOUSE_ROOF cells wide (a wider roof is as
## wide as its picture). A building of another size says so (`inside` on its PoiData or ParajeData); art itself
## is never read here.
const HOUSE_ROWS: int = 4
const HOUSE_SIDE: int = 1
const HOUSE_ROOF: int = 3
## los-parajes: the layout meta naming the shade glyphs the shelter art stands over (shelter_cells).
const SHELTER_META: StringName = &"shelter_glyphs"
const TILE: int = DevIslandTerrain.TILE
## el-manglar: mangrove (slow, shaded) and the hardwood hammock are walked too. la-piedra: and the
## cliff tops. la-boya: and the buoy's steel deck. el-casco-por-dentro: and the freighter's decks, sound
## and rotten; her bulkheads are the one ground on land nobody walks (they stop a step).
const WALKABLE: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.ROCK,
	DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.MANGROVE, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CLIFF,
	DataEnums.Terrain.STEEL_DECK, DataEnums.Terrain.WRECK_INTERIOR, DataEnums.Terrain.ROTTEN_DECK,
]
## Land a secret piece may hide on: walkable ground that is not shallows or rock (secret-cay
## "Hiding spots").
## el-manglar: a piece may hide in the mangrove's roots and on the hammock too.
const LAND: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.MANGROVE,
	DataEnums.Terrain.HAMMOCK,
]
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

var terrain: GridTerrain = GridTerrain.new()
## Columns and rows.
var size: Vector2i = Vector2i.ZERO
var palms: Array[Vector2i] = []
## Coconuts on each palm, parallel to `palms`.
var palm_coconuts: Array[int] = []
var workbench: Vector2i = Vector2i(-1, -1)
var solo_spawn: Vector2i = Vector2i(-1, -1)
var coop_spawns: Array[Vector2i] = []
var tide_pools: Array[Vector2i] = []
## The beach cell of the raft's build site; (-1, -1) when the layout has none.
var raft_site: Vector2i = Vector2i(-1, -1)
## The cells shaded by the hut (the coast cay's observation post), and by any other roof (los-parajes:
## a dressed island's camp).
var hut_cells: Array[Vector2i] = []
## los-parajes: the shaded cells the island's shelter art stands over: those of the glyphs the layout's
## SHELTER_META names (a dressed island names its base layout's shade glyphs), else every shaded cell.
var shelter_cells: Array[Vector2i] = []
## The shore cells of drinkable water.
var drink_spots: Array[Vector2i] = []
## Each sign: {cell: Vector2i, sign: IslandSignData}, in reading order.
var signs: Array[Dictionary] = []
## Each pick-up: {cell: Vector2i, item_id: StringName, count: int, respawn: int, group: StringName}.
var pickups: Array[Dictionary] = []
## The chest's cell (secret-cay); (-1, -1) when the layout has none.
var chest: Vector2i = Vector2i(-1, -1)
## Each scenery cell: {cell: Vector2i, decor_id: StringName}, in reading order. la-red-fantasma: a
## route's starter POI stands here too, under its POI id, so it is drawn from its look and every
## keeper keeps clear of it.
var decor: Array[Dictionary] = []
## los-parajes: each creature the host stands on the island: {cell: Vector2i, creature_id: StringName},
## in reading order.
var creature_posts: Array[Dictionary] = []
## la-red-fantasma: route id -> the anchor cell of its starter POI (the layout's `route_starts`).
var route_starts: Dictionary[StringName, Vector2i] = {}
## el-faro (island-generation "Standing POIs"): POI id -> the anchor cell of a standing POI (the
## layout's `poi_cells`), which stands in `decor` under its POI id too.
var poi_cells: Dictionary[StringName, Vector2i] = {}

var _layout: IslandLayoutData
# la-que-no-salio: `inland_cell`'s answer once asked for.
var _inland: Vector2i = Vector2i(-1, -1)
var _inland_read: bool = false
var _problems: PackedStringArray = PackedStringArray()


## The reading of `layout`. `catalog` (the game's by default) names the looks its standing POIs are drawn
## under: a worker thread passes its own (cada-hilo-con-lo-suyo).
static func build(layout: IslandLayoutData, catalog: ContentCatalog = null) -> IslandLayout:
	var built := IslandLayout.new()
	built._read(layout, catalog)
	return built


## Whether this is a reading of `layout` itself, not of one that reads the same.
func is_of(layout: IslandLayoutData) -> bool:
	return _layout == layout


## The chain that generated the layout (its text's `chain` line); empty for a drawn island.
func chain_id() -> StringName:
	return _layout.get_meta(IslandLayoutWriter.CHAIN_META, &"") if _layout != null else &""


## Where arriving players stand, in join order: the co-op spawn points. The first is also the
## solo spawn, so a lone arrival always stands on the first landing cell.
func landing_cells() -> Array[Vector2i]:
	return coop_spawns


## The pixel position of the middle of `cell`.
static func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


## el-palo-a-la-vista: the ground the raft (and its site) is drawn over when it is built on `site`: four
## tiles along the row it lies on and the one behind, from the site toward the land beside it (`side`:
## StructureArt.land_side, -1 west, 1 east, 0 between two waters).
static func raft_ground(site: Vector2i, side: int) -> Array[Vector2i]:
	var under: Array[Vector2i] = []
	for dy: int in [-1, 0]:
		for along: int in RAFT_TILES if side != 0 else RAFT_TILES + 1:
			under.append(site + Vector2i(along * side if side != 0 else along - RAFT_TILES / 2, dy))
	return under


## cada-cosa-a-mano: the ground where the raft built on `site` is used: what it is drawn over (`raft_ground`)
## and the cells round its site, where its jobs, its locker and its stove stand. Nobody is stood there and
## nothing to read or pick up is put there. Empty on an island with no site.
static func raft_berth(site: Vector2i, side: int) -> Array[Vector2i]:
	var berth: Array[Vector2i] = []
	if site.x < 0:
		return berth
	berth = raft_ground(site, side)
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cell: Vector2i = site + Vector2i(dx, dy)
			if not berth.has(cell):
				berth.append(cell)
	return berth


## cada-cosa-a-mano: `cells` and every cell within `gap` tiles of one of them (the larger of the two axes).
static func with_round(cells: Array[Vector2i], gap: int = 1) -> Array[Vector2i]:
	var wide: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		for dy: int in range(-gap, gap + 1):
			for dx: int in range(-gap, gap + 1):
				wide[cell + Vector2i(dx, dy)] = true
	var out: Array[Vector2i] = []
	out.assign(wide.keys())
	return out


## What is wrong with the data: a glyph with no terrain, a row of another length, a missing
## spawn point, palm or workbench. Empty when it is sound.
func problems() -> PackedStringArray:
	return _problems


## Every cell a player on foot can reach from `start` over land and shallows.
func reachable_from(start: Vector2i) -> Dictionary[Vector2i, bool]:
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in STEPS:
			var next: Vector2i = cell + step
			if seen.has(next) or not terrain.cells.has(next) or not WALKABLE.has(terrain.cells[next]):
				continue
			seen[next] = true
			queue.append(next)
	return seen


## How many steps a player on foot needs from `start` to each cell it can reach, over land and
## shallows (the same WALKABLE set as reachable_from: never deep water). Breadth-first.
func walk_distances_from(start: Vector2i) -> Dictionary[Vector2i, int]:
	var distances: Dictionary[Vector2i, int] = {start: 0}
	var queue: Array[Vector2i] = [start]
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in STEPS:
			var next: Vector2i = cell + step
			if distances.has(next) or not terrain.cells.has(next) or not WALKABLE.has(terrain.cells[next]):
				continue
			distances[next] = distances[cell] + 1
			queue.append(next)
	return distances


## secret-cay "Hiding spots" and "Hiding-spot fallback": the land cells a piece may hide on,
## measured from the landing (the solo spawn), in reading order. Strict: between the tuning's
## percentiles of land walking distance and 4-10 tiles (straight line) from the nearest feature of
## a kind it lists, on no feature, spawn or other marked cell. When that list is empty the rule
## relaxes in order: the fallback band, then no feature-distance limit, then any reachable land
## cell that is not taken. Empty only when the island has no such cell.
func hiding_spots(tuning: SecretTuning, catalog: ContentCatalog = null) -> Array[Vector2i]:
	var distances: Dictionary[Vector2i, int] = walk_distances_from(solo_spawn)
	var taken: Dictionary[Vector2i, bool] = taken_cells()
	var features: Array[Dictionary] = _features(tuning, catalog)
	var land_steps: Array[int] = []
	var candidates: Array[Vector2i] = []
	for cell: Vector2i in distances:
		if not LAND.has(terrain.cells[cell]):
			continue
		land_steps.append(distances[cell])
		if not taken.has(cell):
			candidates.append(cell)
	if candidates.is_empty():
		return candidates
	land_steps.sort()
	candidates.sort_custom(_reading_order)
	var near: Dictionary[Vector2i, float] = {}
	for cell: Vector2i in candidates:
		near[cell] = _nearest_feature(cell, features)["tiles"]
	var passes: Array[Array] = [
		[tuning.spot_percentile_min, tuning.spot_percentile_max, true],
		[tuning.spot_fallback_percentile_min, tuning.spot_fallback_percentile_max, true],
		[tuning.spot_fallback_percentile_min, tuning.spot_fallback_percentile_max, false],
	]
	for rule: Array in passes:
		var low: int = _quantile(land_steps, rule[0])
		var high: int = _quantile(land_steps, rule[1])
		var spots: Array[Vector2i] = []
		for cell: Vector2i in candidates:
			if distances[cell] < low or distances[cell] > high:
				continue
			if rule[2] and (near[cell] < tuning.spot_feature_min_tiles or near[cell] > tuning.spot_feature_max_tiles):
				continue
			spots.append(cell)
		if not spots.is_empty():
			return spots
	return candidates


## The kind of spot `cell` is, for the map's hint: the kind of its nearest feature of a kind the
## tuning lists (`palm`, a pick-up's group such as `flotsam`, `tide_pool`, `workbench`,
## `raft_site`); the first in reading order on a tie; `default` when the island has none.
func spot_kind(cell: Vector2i, tuning: SecretTuning = null, catalog: ContentCatalog = null) -> StringName:
	var nearest: Dictionary = _nearest_feature(cell, _features(tuning if tuning != null else SecretTuning.standard(), catalog))
	return nearest["kind"]



# The features a spot is measured from, in reading order: {cell, kind}.
func _features(tuning: SecretTuning, catalog: ContentCatalog) -> Array[Dictionary]:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var kinds: Array[StringName] = tuning.spot_feature_kinds
	var found: Array[Dictionary] = []
	if kinds.has(&"palm"):
		for cell: Vector2i in palms:
			found.append({"cell": cell, "kind": &"palm"})
	if kinds.has(&"pickup"):
		for pickup: Dictionary in pickups:
			if SecretRules.is_secret(content.get_entry(&"items", pickup["item_id"])):
				continue
			var group: StringName = pickup["group"]
			found.append({"cell": pickup["cell"], "kind": group if not group.is_empty() else &"pickup"})
	if kinds.has(&"tide_pool"):
		for cell: Vector2i in tide_pools:
			found.append({"cell": cell, "kind": &"tide_pool"})
	if kinds.has(&"workbench") and workbench.x >= 0:
		found.append({"cell": workbench, "kind": &"workbench"})
	if kinds.has(&"raft_site") and raft_site.x >= 0:
		found.append({"cell": raft_site, "kind": &"raft_site"})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _reading_order(a["cell"], b["cell"]))
	return found


# {tiles, kind} of the feature nearest `cell` in a straight line; INF and `default` with none.
func _nearest_feature(cell: Vector2i, features: Array[Dictionary]) -> Dictionary:
	var best: Dictionary = {"tiles": INF, "kind": &"default"}
	for feature: Dictionary in features:
		var tiles: float = Vector2(cell).distance_to(Vector2(feature["cell"]))
		if tiles < best["tiles"]:
			best = {"tiles": tiles, "kind": feature["kind"]}
	return best


## los-que-se-quedan: whether `cell` is dry open ground (of the `kinds` asked for) with nothing standing
## or lying on it.
func is_open_ground(cell: Vector2i, kinds: Array[int] = OPEN_GROUND) -> bool:
	return kinds.has(terrain.terrain_at(cell)) and is_free(cell)


## el-ahogado: whether nothing stands or lies on `cell`, whatever its ground.
func is_free(cell: Vector2i) -> bool:
	return not hut_cells.has(cell) and not taken_cells().has(cell) and not poi_cells.values().has(cell) and not route_starts.values().has(cell)


## Every cell something already stands on: spawns, palms, pick-ups, tide pools, the workbench, the
## raft site, drinking spots, signs, the chest and the decor; la-que-no-salio: and the cell kept for what
## somebody left far inland.
func taken_cells() -> Dictionary[Vector2i, bool]:
	var taken: Dictionary[Vector2i, bool] = _laid_cells()
	if inland_cell() != InlandPieces.NO_CELL:
		taken[inland_cell()] = true
	return taken


## la-que-no-salio: the cell this island keeps for what somebody left far inland (InlandPieces.cell_for),
## worked out the first time it is asked for; InlandPieces.NO_CELL on an island that keeps none.
func inland_cell() -> Vector2i:
	if not _inland_read:
		_inland_read = true
		_inland = InlandPieces.cell_for(self, _layout.rows if _layout != null else PackedStringArray(), _laid_cells())
	return _inland


# What the island's own rows stand and lay.
func _laid_cells() -> Dictionary[Vector2i, bool]:
	var taken: Dictionary[Vector2i, bool] = {solo_spawn: true}
	var lists: Array[Array] = [coop_spawns, palms, tide_pools, drink_spots, [workbench, raft_site, chest]]
	for list: Array in lists:
		for cell: Vector2i in list:
			taken[cell] = true
	for pickup: Dictionary in pickups:
		taken[pickup["cell"]] = true
	for sign_entry: Dictionary in signs:
		taken[sign_entry["cell"]] = true
	for decor_entry: Dictionary in decor:
		taken[decor_entry["cell"]] = true
	for post: Dictionary in creature_posts:
		taken[post["cell"]] = true
	return taken


# The step count at quantile `q` of `sorted`, nearest rank.
static func _quantile(sorted: Array[int], q: float) -> int:
	return sorted[clampi(roundi(q * (sorted.size() - 1)), 0, sorted.size() - 1)]


static func _reading_order(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or a.y == b.y and a.x < b.x


func _read(layout: IslandLayoutData, catalog: ContentCatalog) -> void:
	_layout = layout
	terrain.default_terrain = DataEnums.Terrain.DEEP
	size = Vector2i(layout.rows[0].length() if not layout.rows.is_empty() else 0, layout.rows.size())
	var spawns: Dictionary[String, Vector2i] = {}
	var ground: Dictionary[String, DataEnums.Terrain] = _bare_glyphs()
	for y: int in layout.rows.size():
		var row: String = layout.rows[y]
		if row.length() != size.x:
			_problems.append("row %d has %d cells, not %d" % [y, row.length(), size.x])
		for x: int in row.length():
			if ground.has(row[x]):
				terrain.set_cell(Vector2i(x, y), ground[row[x]])
			else:
				_read_cell(Vector2i(x, y), row[x], spawns)
	_share_coconuts()
	for glyph: String in layout.coop_spawn_glyphs:
		if spawns.has(glyph):
			coop_spawns.append(spawns[glyph])
		else:
			_problems.append("no co-op spawn point '%s'" % glyph)
	solo_spawn = spawns.get(layout.solo_spawn_glyph, Vector2i(-1, -1))
	if not spawns.has(layout.solo_spawn_glyph):
		_problems.append("no solo spawn point")
	# A layout that names no palm glyph (a reef with no grove) needs no palm.
	if palms.is_empty() and not layout.palm_glyph.is_empty():
		_problems.append("no palms")
	for index: int in layout.nest_palms:
		if index < 0 or index >= palms.size():
			_problems.append("nest palm %d is not a palm" % index)
	_read_starts()
	_read_pois(catalog)
	_read_indoors(catalog)
	_mark_standing()
	_clear_the_bed()


# ultima-vuelta: a find that a drawn island's map puts in the raft's site is laid beside it, on the nearest free
# ground: the site shows what has been put in it (RaftPieces), and a board or a rope lying loose there looked put
# in. The map and the seeds stay as they are; a generated island lays its finds by its own rules (PoiPlacer).
func _clear_the_bed() -> void:
	if not chain_id().is_empty():
		return
	var bed: Array[Vector2i] = RaftBed.under(terrain, raft_site)
	if not pickups.any(func(pickup: Dictionary) -> bool: return bed.has(pickup["cell"])):
		return
	var keep_off: Array[Vector2i] = with_round(bed)
	var taken: Dictionary[Vector2i, bool] = _laid_cells()
	for pickup: Dictionary in pickups:
		if bed.has(pickup["cell"]):
			pickup["map_cell"] = pickup["cell"]
			pickup["cell"] = _beside(pickup["cell"], keep_off, taken)
			taken[pickup["cell"]] = true


## ultima-vuelta: where the map drew each find: the dice that keep off those cells fall as they always did.
func map_cells() -> Dictionary[Vector2i, bool]:
	var cells: Dictionary[Vector2i, bool] = {}
	for pickup: Dictionary in pickups:
		cells[pickup.get("map_cell", pickup["cell"])] = true
	return cells


## ultima-vuelta: `cell`, or the nearest of `others` when it is in the raft's site, a tile from it or under a find
## that was moved out of there: whoever works at the raft must not be offered something else to pick up.
func off_the_site(cell: Vector2i, others: Array[Vector2i]) -> Vector2i:
	if raft_site.x < 0:
		return cell
	var keep_off: Array[Vector2i] = with_round(RaftBed.under(terrain, raft_site))
	for pickup: Dictionary in pickups:
		if pickup.has("map_cell"):
			keep_off.append(pickup["cell"])
	if not keep_off.has(cell):
		return cell
	var best: Vector2i = cell
	for other: Vector2i in others:
		if not keep_off.has(other) and (best == cell or (other - cell).length_squared() < (best - cell).length_squared()):
			best = other
	return best


# The first free land outside `keep_off` on the way out of it from `cell`: at the water's edge for what the sea left
# there, and not north of the site, under the words over the head of whoever works at it. `cell` when none is near.
func _beside(cell: Vector2i, keep_off: Array[Vector2i], taken: Dictionary[Vector2i, bool]) -> Vector2i:
	var steps: Dictionary[Vector2i, int] = {cell: 0}
	var queue: Array[Vector2i] = [cell]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		var free: bool = not keep_off.has(at) and not taken.has(at) and not hut_cells.has(at) and LAND.has(terrain.terrain_at(at))
		if free and at.y >= cell.y and (_by_the_water(at) or not _by_the_water(cell)):
			return at
		for step: Vector2i in STEPS:
			if not steps.has(at + step) and steps[at] < BESIDE_STEPS and WALKABLE.has(terrain.terrain_at(at + step)):
				steps[at + step] = steps[at] + 1
				queue.append(at + step)
	return cell


func _by_the_water(cell: Vector2i) -> bool:
	return STEPS.any(func(step: Vector2i) -> bool: return TerrainQuery.is_water(terrain.terrain_at(cell + step)))


# la-balsa-de-verdad: what stands on the island for good, told to its ground: the raft's picture keeps off it.
func _mark_standing() -> void:
	for cell: Vector2i in palms + hut_cells + [workbench, chest] + poi_cells.values() + route_starts.values():
		terrain.standing[cell] = true
	for entry: Dictionary in signs:
		terrain.standing[entry["cell"]] = true


# bajo-techo: the ground where a building's picture shows a person inside it, told to the terrain (`indoors`)
# for the players' sun, rain and rest alone. It is no cell of the hut (`hut_cells`, `shaded`): nothing is
# laid, grown, dressed, stood or drawn by it, so every island keeps its text and its dice. A hand-drawn
# island's shelters are houses; a place and a paraje say what they are themselves. The shallows are told too:
# the low tide dries the shore under a kiosk, and only the ground of the moment says whether a cell is one to
# stand on (GridTerrain.is_indoors).
func _read_indoors(catalog: ContentCatalog) -> void:
	var inside: Array[Vector2i] = []
	if chain_id().is_empty():
		inside.append_array(cells_inside(shelter_cells))
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content != null:
		for route_id: StringName in route_starts:
			inside.append_array(_inside_poi(content.get_entry(&"pois", _layout.route_start_pois.get(route_id, &"")) as PoiData, route_starts[route_id]))
		for poi_id: StringName in poi_cells:
			inside.append_array(_inside_poi(content.get_entry(&"pois", poi_id) as PoiData, poi_cells[poi_id]))
		inside.append_array(_inside_parajes(content))
		_read_open_shade(content)
	for cell: Vector2i in inside:
		if not terrain.shaded.has(cell) and WALKABLE.has(terrain.terrain_at(cell)):
			terrain.indoors[cell] = true


# techo-que-tape: the shade of a place whose data says that it is no roof (the beached car), told to the terrain.
func _read_open_shade(content: ContentCatalog) -> void:
	for route_id: StringName in route_starts:
		_open_poi(content.get_entry(&"pois", _layout.route_start_pois.get(route_id, &"")) as PoiData, route_starts[route_id])
	for poi_id: StringName in poi_cells:
		_open_poi(content.get_entry(&"pois", poi_id) as PoiData, poi_cells[poi_id])


func _open_poi(poi: PoiData, anchor: Vector2i) -> void:
	if poi == null or not poi.open_to_sky or poi.shade_tiles < 0:
		return
	var side: int = 2 * poi.shade_tiles + 1
	for cell: Vector2i in _cells_in([Rect2i(-poi.shade_tiles, -poi.shade_tiles, side, side)], anchor):
		if terrain.shaded.has(cell):
			terrain.open_shade[cell] = true


# The ground inside the building of `poi` standing at `anchor`. One that roofs no cell has an inside only when
# its data gives one of its own.
static func _inside_poi(poi: PoiData, anchor: Vector2i) -> Array[Vector2i]:
	if poi == null or (poi.shade_tiles < 0 and poi.inside == PoiData.INSIDE_A_HOUSE):
		return []
	return _cells_in(poi.inside, anchor)


# los-parajes: the ground under and inside the roofed landmarks the island was dressed with (the camp's tarp,
# the bus stop). Under them too: a roof dressed on rock leaves its cells out of `shaded`, or they would read
# as a cave (ParajeDresser), and whoever sat in the bus stop still burned.
func _inside_parajes(content: ContentCatalog) -> Array[Vector2i]:
	var inside: Array[Vector2i] = []
	var landmarks: Array[Dictionary] = decor.filter(func(entry: Dictionary) -> bool:
		return not poi_cells.has(entry["decor_id"]) and not _layout.route_start_pois.values().has(entry["decor_id"]))
	if landmarks.is_empty():
		return inside
	for id: StringName in content.list_ids(&"parajes"):
		var paraje := content.get_entry(&"parajes", id) as ParajeData
		if paraje == null or paraje.shade_tiles < 0 or paraje.landmark_id.is_empty():
			continue
		for entry: Dictionary in landmarks:
			if entry["decor_id"] == paraje.landmark_id:
				var reach: int = paraje.shade_tiles
				inside.append_array(_cells_in([Rect2i(-reach, -reach, 2 * reach + 1, 2 * reach + 1)], entry["cell"]))
				inside.append_array(_cells_in(paraje.inside, entry["cell"]))
	return inside


# The cells of `rects`, measured from `anchor`.
static func _cells_in(rects: Array[Rect2i], anchor: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for rect: Rect2i in rects:
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				cells.append(anchor + Vector2i(x, y))
	return cells


## bajo-techo: the ground where a house over the cells of `roof` shows a person inside it: all it stands in
## front of (`cells_behind`) less its corners, where they are drawn out beside it. Past a roof wider than
## HOUSE_ROOF the picture barely reaches; past the others it does, up to the last row, where the roof slopes in.
static func cells_inside(roof: Array[Vector2i]) -> Array[Vector2i]:
	var inside: Array[Vector2i] = cells_behind(roof, HOUSE_ROWS, 0)
	var narrow: Array[Vector2i] = roof.filter(func(cell: Vector2i) -> bool:
		return not roof.has(cell + Vector2i.UP) and _roof_width(roof, cell) <= HOUSE_ROOF)
	for cell: Vector2i in cells_behind(narrow, HOUSE_ROWS - 1):
		if not roof.has(cell) and not inside.has(cell):
			inside.append(cell)
	return inside


# How many cells of `roof` stand side by side in the row of `cell`, itself among them.
static func _roof_width(roof: Array[Vector2i], cell: Vector2i) -> int:
	var width: int = 1
	for along: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		var next: Vector2i = cell + along
		while roof.has(next):
			width += 1
			next += along
	return width


## a-la-medida, bajo-techo: the ground a building over the cells of `roof` stands in front of: `rows` rows up
## from the back row of each column of the roof, and `side` cells past each side, where the eaves reach. The
## roofed cells themselves are never among them.
static func cells_behind(roof: Array[Vector2i], rows: int = HOUSE_ROWS, side: int = HOUSE_SIDE) -> Array[Vector2i]:
	var behind: Dictionary[Vector2i, bool] = {}
	for roofed: Vector2i in roof:
		if roof.has(roofed + Vector2i.UP):
			continue
		for up: int in range(1, rows + 1):
			for along: int in range(-side, side + 1):
				var cell: Vector2i = roofed + Vector2i(along, -up)
				if not roof.has(cell):
					behind[cell] = true
	return behind.keys()


# el-faro: each standing POI, by POI id as text: its anchor in `poi_cells` and standing in `decor`
# under its POI id, once (los-remos: a route's start at the same POI and cell already put it there).
# A cell off the map is a problem.
func _read_pois(catalog: ContentCatalog) -> void:
	if _layout.poi_cells.is_empty():
		return
	var ids: Array[String] = []
	for poi_id: StringName in _layout.poi_cells:
		ids.append(String(poi_id))
	ids.sort()
	for id: String in ids:
		var poi_id := StringName(id)
		var cell: Vector2i = _layout.poi_cells[poi_id]
		if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
			_problems.append("standing POI %s at %s is off the map" % [poi_id, cell])
			continue
		poi_cells[poi_id] = cell
		# los-remos: a route that starts at a standing POI (the rowboat at the dock) drew it already.
		var look: Dictionary = {"cell": cell, "decor_id": PoiLooks.decor_id(poi_id, cell, catalog)}
		if not decor.has(look):
			decor.append(look)
	decor.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _reading_order(a["cell"], b["cell"]) or a["cell"] == b["cell"] and String(a["decor_id"]) < String(b["decor_id"]))


# la-red-fantasma: each route's starter POI, by route id as text: its anchor in `route_starts` and
# standing in `decor` under its POI id. A start of a route the island does not offer, with no POI or
# off the map is a problem. la-caleta: a route the island may roll (`route_rows`) may start here too,
# and its start may name no POI: it only anchors the route's carrier (Ramón's mooring), with no decor.
func _read_starts() -> void:
	for route_id: StringName in _layout.route_start_pois:
		if not _layout.route_starts.has(route_id):
			_problems.append("start of route %s has no cell" % route_id)
	var rolled: Array[StringName] = []
	for row: ChainRouteEntryData in _layout.route_rows:
		if row != null:
			rolled.append(row.route_id)
	var ids: Array[String] = []
	for route_id: StringName in _layout.route_starts:
		ids.append(String(route_id))
	ids.sort()
	for id: String in ids:
		var route_id := StringName(id)
		var cell: Vector2i = _layout.route_starts[route_id]
		var poi_id: StringName = _layout.route_start_pois.get(route_id, &"")
		var offered: bool = _layout.route_ids.has(route_id)
		if not offered and not rolled.has(route_id):
			_problems.append("start of route %s, which the island does not offer" % route_id)
		elif poi_id.is_empty() and offered:
			_problems.append("start of route %s names no POI" % route_id)
		elif cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
			_problems.append("start of route %s at %s is off the map" % [route_id, cell])
		else:
			route_starts[route_id] = cell
			if not poi_id.is_empty():
				decor.append({"cell": cell, "decor_id": poi_id})
	if not route_starts.is_empty():
		decor.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _reading_order(a["cell"], b["cell"]) or a["cell"] == b["cell"] and String(a["decor_id"]) < String(b["decor_id"]))


# The glyphs that say what the ground is and nothing else (the sea, the sand): most of a map, so they
# are told apart once and not cell by cell.
func _bare_glyphs() -> Dictionary[String, DataEnums.Terrain]:
	var marks: Array = [
		_layout.palm_glyph, _layout.workbench_glyph, _layout.tide_pool_glyph, _layout.raft_site_glyph,
		_layout.drink_glyph, _layout.solo_spawn_glyph, _layout.chest_glyph,
	]
	marks.append_array(_layout.decor_glyphs.keys())
	marks.append_array(_layout.creature_glyphs.keys())
	marks.append_array(_layout.signs.map(func(sign_data: IslandSignData) -> String: return sign_data.glyph))
	marks.append_array(_layout.pickups.map(func(entry: IslandGlyphData) -> String: return entry.glyph))
	var bare: Dictionary[String, DataEnums.Terrain] = {}
	for glyph: String in _layout.terrain_glyphs:
		if not marks.has(glyph) and not _layout.shade_glyphs.contains(glyph) and not _layout.coop_spawn_glyphs.contains(glyph):
			bare[glyph] = _layout.terrain_glyphs[glyph]
	return bare


func _read_cell(cell: Vector2i, glyph: String, spawns: Dictionary[String, Vector2i]) -> void:
	if not _layout.terrain_glyphs.has(glyph):
		_problems.append("unknown glyph '%s' at %s" % [glyph, cell])
		return
	terrain.set_cell(cell, _layout.terrain_glyphs[glyph])
	if _layout.shade_glyphs.contains(glyph):
		terrain.shaded[cell] = true
		hut_cells.append(cell)
		if String(_layout.get_meta(SHELTER_META, _layout.shade_glyphs)).contains(glyph):
			shelter_cells.append(cell)
	if glyph == _layout.palm_glyph:
		palms.append(cell)
	elif glyph == _layout.workbench_glyph:
		workbench = cell
	elif glyph == _layout.tide_pool_glyph:
		tide_pools.append(cell)
	elif not _layout.raft_site_glyph.is_empty() and glyph == _layout.raft_site_glyph:
		raft_site = cell
	elif not _layout.drink_glyph.is_empty() and glyph == _layout.drink_glyph:
		drink_spots.append(cell)
	elif glyph == _layout.solo_spawn_glyph or _layout.coop_spawn_glyphs.contains(glyph):
		spawns[glyph] = cell
	elif not _layout.chest_glyph.is_empty() and glyph == _layout.chest_glyph:
		chest = cell
	if _layout.decor_glyphs.has(glyph):
		decor.append({"cell": cell, "decor_id": _layout.decor_glyphs[glyph]})
	if _layout.creature_glyphs.has(glyph):
		creature_posts.append({"cell": cell, "creature_id": _layout.creature_glyphs[glyph]})
	for sign_data: IslandSignData in _layout.signs:
		if sign_data.glyph == glyph:
			signs.append({"cell": cell, "sign": sign_data})
	for entry: IslandGlyphData in _layout.pickups:
		if entry.glyph == glyph:
			pickups.append({"cell": cell, "item_id": entry.item_id, "count": entry.count, "respawn": entry.respawn, "group": entry.group, "scaling": entry.party_scaling_per_extra_player})


# The coconuts go round the palms in reading order, so the first palms hold the extra ones.
func _share_coconuts() -> void:
	if palms.is_empty():
		return
	var base: int = _layout.coconut_total / palms.size()
	var extra: int = _layout.coconut_total % palms.size()
	for i: int in palms.size():
		palm_coconuts.append(base + (1 if i < extra else 0))
