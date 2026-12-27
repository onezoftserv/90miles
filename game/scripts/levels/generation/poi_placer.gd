class_name PoiPlacer
extends RefCounted
## island-generator design §4 steps 9–14 on a painted grid: the landing, the walk map, the raft
## site, the POIs and their pieces, the ambient pick-ups and the routes. Every choice is an
## integer draw from its stage's generator; candidates are always listed in reading order.

const T := DataEnums.Terrain
## Half-tiles per second for a lone walker (MovementModel.WALK_SPEED tiles a second, 2 a tile).
const HALF_TILES_PER_S: float = MovementModel.WALK_SPEED * 2.0
## The chamfer walk is at most 6.1% longer than the Euclidean path, so lower bands are raised by
## 7%: an island accepted here also passes the tests' AStarGrid2D measure.
const LOWER_BAND_RAISE: float = 1.07
## Anchors tried per POI before it fits nowhere.
const ANCHOR_TRIES: int = 20
## el-manglar: mangrove and the hardwood hammock are land too.
## la-boya: the buoy's steel deck is land too.
const LAND_TERRAIN: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK, T.MANGROVE, T.HAMMOCK, T.CLIFF, T.STEEL_DECK]
## el-manglar: water this far (Chebyshev tiles) or nearer to deep water is the sea's, not a channel's.
const CHANNEL_FROM_SEA: int = 3

var chain: ChainData
var catalog: ContentCatalog
var grid: IslandGrid
var terrain: PackedInt32Array
var to_water: PackedInt32Array
var lee_coast: PackedInt32Array
var shore_width: int = 0
## los-yates: the cells the painter marked for its own POIs (the yacht flat's berths); none on any other.
var sites: Array[Vector2i] = []
## la-otra-mitad: 1 on the cells of the beach that the hurricane's wind blows onto; empty on an island without one.
var windward_beach := PackedInt32Array()
var walkable: PackedInt32Array
## el-manglar: Chebyshev tiles to deep water, made the first time a CHANNEL placement asks.
var _to_deep := PackedInt32Array()
## las-noventa-millas: Chebyshev tiles to land, made the first time an OFFSHORE placement asks.
var _to_land := PackedInt32Array()

var failures := PackedStringArray()
var landing: Array[Vector2i] = []
var raft_site := Vector2i(-1, -1)
## Half-tile walk distances from the first landing cell; -1 where it cannot walk.
var walk := PackedInt32Array()
## Each placed POI: {id: StringName, anchor: Vector2i, centre: Vector2i}. The centre is where its walk
## band is measured (owner, 2026-12-08): see `centre_of`.
var pois: Array[Dictionary] = []
var shaded: Array[Vector2i] = []
var palms: Array[Vector2i] = []
var coconuts: int = 0
## The POI whose palms these are (its harvest effects are the climb's cost).
var climb_poi: StringName = &""
## el-casco-por-dentro: the POIs the painter itself has a place for (POI id -> its anchor: the
## freighter's hull, where the ship lies), and the ship's rooms (room id -> their cells, which a loot
## row names with `SpawnEntryData.room`). Both empty on every island without a ship.
var anchors: Dictionary[StringName, Vector2i] = {}
var rooms: Dictionary[StringName, Array] = {}
## el-casco-por-dentro: what is written on the ship: {cell, sign: IslandSignData}, for the island's text.
var hull_signs: Array[Dictionary] = []
## Each pick-up: {cell, item_id, count, respawn, group, scaling}.
var pickups: Array[Dictionary] = []
var routes: Array[StringName] = []
## la-red-fantasma: each offered route's starter POI (its chain row's `starter_poi_id`) that found a
## place: route id -> {id: StringName, anchor: Vector2i, centre: Vector2i}. Kept off `pois`, so the
## zone count, spacing, spread and walk checks never see it and it never costs an attempt.
var starters: Dictionary[StringName, Dictionary] = {}
## la-red-fantasma: the offered routes whose starter POI fitted nowhere (their carrier waits by the
## raft site, as before).
var starters_missed: Array[StringName] = []

# Cell index -> true for every marker and piece.
var _taken: Dictionary[int, bool] = {}
# las-plumas: the loot rows marked `laid_last` of each placed POI, then of each starter, in placing
# order: {entry, poi_id, anchor, index (its place in the POI's loot)}. Laid by `place_last`.
var _last_rows: Array[Dictionary] = []
# el-escondite: the island's POIs marked `placed_last`, in the chain's order, waiting for
# `place_last_pois`: {poi, required}.
var _last_pois: Array[Dictionary] = []
# el-casco-por-dentro: cell index -> true for every cell of the ship's rooms: only a loot row naming a
# room lays there, and no other POI stands there.
var _aboard: Dictionary[int, bool] = {}


func _init(template: ChainData, content: ContentCatalog, painted: Dictionary) -> void:
	chain = template
	catalog = content
	grid = painted["grid"]
	terrain = painted["terrain"]
	to_water = painted["to_water"]
	lee_coast = painted["lee_coast"]
	shore_width = painted["shore_width"]
	if painted.has("sites"):
		sites.assign(painted["sites"])
	windward_beach = painted.get("windward_beach", PackedInt32Array())
	# el-manglar: a cost mask, so a walk through the roots counts their half speed.
	walkable = grid.walk_costs(terrain)
	anchors.assign(painted.get("anchors", {}))
	rooms.assign(painted.get("rooms", {}))
	hull_signs.assign(painted.get("signs", []))
	for written: Dictionary in hull_signs:
		_taken[grid.index_of(written["cell"])] = true
	# el-cofre-del-capitan: nothing is laid where a set piece aboard stands.
	for held: Vector2i in (painted.get("set_piece_cells", {}) as Dictionary).values():
		_taken[grid.index_of(held)] = true
	for cells: Array in rooms.values():
		for cell: Vector2i in cells:
			_aboard[grid.index_of(cell)] = true


## Runs every step; failures says why the attempt cannot be used (empty when it can).
func place(landing_rng: RandomNumberGenerator, pois_rng: RandomNumberGenerator, pickups_rng: RandomNumberGenerator, routes_rng: RandomNumberGenerator, relaxed: bool) -> void:
	if not _place_landing(landing_rng):
		return
	walk = grid.chamfer_walk(walkable, landing[0])
	# island-zones: an island whose far end is outside its band is rejected here, before its POIs
	# are tried (a landing in the middle of a long island is the usual reason for a reroll).
	if not _far_end_fits():
		return
	_place_raft_site(landing_rng)
	_place_pois(pois_rng, relaxed)
	# reef-growth: zones bunched on one arm make a short island of a long one; rerolled here,
	# before the pick-ups and the layout are made.
	if failures.is_empty() and not _zones_spread():
		return
	_place_ambient(pickups_rng)
	_roll_routes(routes_rng)


## The half-tile band of a band in seconds: the upper as it is, the lower raised by 7%.
static func walk_band(seconds: Vector2) -> Vector2i:
	return Vector2i(ceili(seconds.x * LOWER_BAND_RAISE * HALF_TILES_PER_S), floori(seconds.y * HALF_TILES_PER_S))


# Whether the farthest land from the first landing cell lies inside the chain's far-end band.
func _far_end_fits() -> bool:
	var far: int = -1
	for i: int in terrain.size():
		if walk[i] > far and LAND_TERRAIN.has(terrain[i]):
			far = walk[i]
	var band: Vector2i = walk_band(chain.far_end_walk_s)
	if far >= band.x and far <= band.y:
		return true
	failures.append("walk: far end is %.1f s away, not %.1f-%.1f" % [far / HALF_TILES_PER_S, chain.far_end_walk_s.x, chain.far_end_walk_s.y])
	return false


## reef-growth: half-tiles a lone walker covers between the two POI centres lying farthest apart:
## the walk from the centre farthest from the landing (`walked`, ties in list order) to the centre
## farthest from it. 0 with fewer than two POIs.
static func zone_spread(grid_of: IslandGrid, walkable_mask: PackedInt32Array, placed: Array[Dictionary], walked: PackedInt32Array) -> int:
	var from := Vector2i(-1, -1)
	var far: int = -1
	var centres: Array[Vector2i] = []
	for poi: Dictionary in placed:
		var centre: Vector2i = poi.get("centre", poi["anchor"])
		if not grid_of.has(centre):
			continue
		centres.append(centre)
		var at: int = walked[grid_of.index_of(centre)]
		if at > far:
			far = at
			from = centre
	if centres.size() < 2 or far < 0:
		return 0
	var across: PackedInt32Array = grid_of.chamfer_walk(walkable_mask, from)
	var spread: int = 0
	for centre: Vector2i in centres:
		spread = maxi(spread, across[grid_of.index_of(centre)])
	return spread


## The least half-tiles of `zone_spread` a chain asks: its seconds raised by 7%, as a lower band.
static func spread_floor(seconds: float) -> int:
	return ceili(seconds * LOWER_BAND_RAISE * HALF_TILES_PER_S)


# Whether the zones lie as far apart as the chain asks (always, when it asks nothing).
func _zones_spread() -> bool:
	if chain.poi_spread_walk_s <= 0.0:
		return true
	var spread: int = zone_spread(grid, walkable, pois, walk)
	if spread >= spread_floor(chain.poi_spread_walk_s):
		return true
	failures.append("walk: zones spread %.1f s, under %.1f" % [spread / HALF_TILES_PER_S, chain.poi_spread_walk_s])
	return false


func _at(cell: Vector2i) -> int:
	return terrain[grid.index_of(cell)]


func is_land(cell: Vector2i) -> bool:
	return grid.has(cell) and LAND_TERRAIN.has(_at(cell))


func _beside(cell: Vector2i, kinds: Array) -> bool:
	for step: Vector2i in IslandGrid.ORTHOGONAL:
		var next: Vector2i = cell + step
		if grid.has(next) and kinds.has(_at(next)):
			return true
	return false


func _reached(cell: Vector2i) -> bool:
	return walk[grid.index_of(cell)] >= 0


static func _squared(a: Vector2i, b: Vector2i) -> int:
	var d: Vector2i = a - b
	return d.x * d.x + d.y * d.y


# Sorts `cells` by squared distance from `from`, then reading order.
static func _by_distance(cells: Array[Vector2i], from: Vector2i) -> Array[Vector2i]:
	var keyed: Array[Vector2i] = cells.duplicate()
	keyed.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da: int = _squared(a, from)
		var db: int = _squared(b, from)
		return da < db or da == db and (a.y < b.y or a.y == b.y and a.x < b.x))
	return keyed


# Step 9.
func _place_landing(rng: RandomNumberGenerator) -> bool:
	var candidates: Array[Vector2i] = []
	var shore: Array[Vector2i] = []
	for i: int in terrain.size():
		var cell: Vector2i = grid.cell_of(i)
		# la-boya: on the chain's landing terrain (beach, the buoy's steel deck).
		if terrain[i] != chain.landing_terrain or not _beside(cell, [T.SHALLOWS]):
			continue
		shore.append(cell)
		if lee_coast[i] != 0:
			candidates.append(cell)
	if candidates.is_empty():
		failures.append("landing: no lee beach beside shallows")
		return false
	var total := Vector2i.ZERO
	for cell: Vector2i in candidates:
		total += cell
	var centroid: Vector2i = total / candidates.size()
	var middle: Vector2i = _by_distance(candidates, centroid)[0]
	var nearest: Array[Vector2i] = _by_distance(candidates, middle)
	var first: Vector2i = nearest[rng.randi_range(0, mini(5, nearest.size()) - 1)]
	landing = [first]
	for cell: Vector2i in _by_distance(shore, first):
		if landing.size() >= chain.landing_cell_count:
			break
		if cell != first:
			landing.append(cell)
	for cell: Vector2i in landing:
		_taken[grid.index_of(cell)] = true
	return true


# Step 11: a beach cell in the raft band, nearest the band's middle (la-boya: a cell of the chain's
# landing terrain, and beside the shallows when the chain asks; el-palo-a-la-vista: a raft tied on the rim
# of so small a place never lies over the middle, where its signature POI stands).
func _place_raft_site(rng: RandomNumberGenerator) -> void:
	var band: Vector2i = walk_band(chain.raft_site_walk_s)
	var middle: int = (band.x + band.y) / 2
	var best: int = IslandGrid.FAR
	var ties: Array[Vector2i] = []
	for i: int in terrain.size():
		if terrain[i] != chain.landing_terrain or _taken.has(i) or walk[i] < band.x or walk[i] > band.y:
			continue
		if chain.raft_site_beside_water and (not _beside(grid.cell_of(i), [T.SHALLOWS]) or _raft_covers_signature(grid.cell_of(i))):
			continue
		var off: int = absi(walk[i] - middle)
		if off < best:
			best = off
			ties = []
		if off == best:
			ties.append(grid.cell_of(i))
	if ties.is_empty():
		failures.append("raft site: no beach cell in its walk band")
		return
	raft_site = ties[rng.randi_range(0, ties.size() - 1)]
	_taken[grid.index_of(raft_site)] = true


# el-palo-a-la-vista: whether a raft on `site` is drawn over ground as far from the water as the
# signature POI asks for (the buoy's mast, whose lower half and board it hid).
func _raft_covers_signature(site: Vector2i) -> bool:
	var signature := catalog.get_entry(&"pois", chain.signature_poi_id) as PoiData
	if signature == null or signature.anchor_min_water_tiles <= 0:
		return false
	var side: int = -1 if is_land(site + Vector2i.LEFT) else (1 if is_land(site + Vector2i.RIGHT) else 0)
	return IslandLayout.raft_ground(site, side).any(func(cell: Vector2i) -> bool: return is_land(cell) and to_water[grid.index_of(cell)] >= signature.anchor_min_water_tiles)


# Step 12.
func _place_pois(rng: RandomNumberGenerator, relaxed: bool) -> void:
	var order: Array[Dictionary] = []
	var seen: Dictionary[StringName, bool] = {}
	if not chain.signature_poi_id.is_empty():
		order.append({"id": chain.signature_poi_id, "required": true})
		seen[chain.signature_poi_id] = true
	for poi_id: StringName in chain.guaranteed_poi_ids:
		if not seen.has(poi_id):
			order.append({"id": poi_id, "required": true})
			seen[poi_id] = true
	var rolled: Array[String] = []
	for poi_id: StringName in chain.poi_chances:
		if not seen.has(poi_id):
			rolled.append(String(poi_id))
	rolled.sort()
	if chain.rolled_poi_count.y >= 0:
		for poi_id: StringName in _drawn(rolled, rng):
			if not relaxed:
				order.append({"id": poi_id, "required": false})
	else:
		for poi_id: String in rolled:
			var chance: float = chain.poi_chances[StringName(poi_id)]
			var kept: bool = IslandSeeds.roll(rng, chance)
			if kept and not relaxed:
				order.append({"id": StringName(poi_id), "required": false})
	for entry: Dictionary in order:
		var poi := catalog.get_entry(&"pois", entry["id"]) as PoiData
		if poi == null:
			failures.append("poi %s: no such POI" % entry["id"])
			continue
		# el-escondite: one placed last waits for the starters (`place_last_pois`), drawing nothing here.
		if poi.placed_last:
			_last_pois.append({"poi": poi, "required": entry["required"]})
			continue
		if not _place_poi(poi, rng) and entry["required"]:
			failures.append("poi %s: fits nowhere" % poi.id)
	_check_count(pois.size() + _last_pois.size())


# The island's POI count against the chain's.
func _check_count(count: int) -> void:
	if count < chain.poi_count.x or count > chain.poi_count.y:
		failures.append("pois: %d placed, not %d-%d" % [count, chain.poi_count.x, chain.poi_count.y])


# reef-growth: a drawn number of the rolled zones (ChainData.rolled_poi_count), picked one at a
# time by weight (their `poi_chances`, in thousandths) from `rolled`, which is sorted by id. The
# draws are made whether or not the attempt is relaxed, so the generator's stream does not move.
func _drawn(rolled: Array[String], rng: RandomNumberGenerator) -> Array[StringName]:
	var picked: Array[StringName] = []
	var rest: Array[String] = rolled.duplicate()
	var wanted: int = rng.randi_range(maxi(0, chain.rolled_poi_count.x), maxi(0, chain.rolled_poi_count.y))
	while picked.size() < wanted and not rest.is_empty():
		var total: int = 0
		for poi_id: String in rest:
			total += maxi(0, roundi(chain.poi_chances[StringName(poi_id)] * 1000.0))
		if total <= 0:
			break
		var draw: int = rng.randi_range(0, total - 1)
		for k: int in rest.size():
			draw -= maxi(0, roundi(chain.poi_chances[StringName(rest[k])] * 1000.0))
			if draw < 0:
				picked.append(StringName(rest.pop_at(k)))
				break
	return picked


## A POI's centre: of its cells (the anchor and every piece), the one reached from the landing that
## lies nearest their integer mean, ties in reading order. A walk band is measured to it, so a spot
## whose pieces spread out (the traps' rope, the grove's palms) is timed to its middle, not its marker.
static func centre_of(cells: Array[Vector2i], grid_of: IslandGrid, walked: PackedInt32Array) -> Vector2i:
	var total := Vector2i.ZERO
	for cell: Vector2i in cells:
		total += cell
	var mean: Vector2i = total / maxi(1, cells.size())
	var best := Vector2i(-1, -1)
	for cell: Vector2i in _by_distance(cells, mean):
		if grid_of.has(cell) and walked[grid_of.index_of(cell)] >= 0:
			best = cell
			break
	return best


# How far (tiles) a POI's pieces may lie from its anchor.
static func _reach(poi: PoiData) -> int:
	var reach: int = maxi(0, poi.shade_tiles)
	if poi.palm_count.y > 0:
		reach = maxi(reach, poi.palm_within_tiles)
	for entry: SpawnEntryData in poi.loot:
		# las-plumas: a row laid last never widens where the POI's anchor may stand.
		if not entry.laid_last:
			reach = maxi(reach, entry.within_tiles)
	return reach


## el-faro: the cells a standing POI's art covers behind its base (PoiData.rows_behind): the rows
## north of its shade block, as wide as the block, else north of its anchor, three wide.
static func behind_cells(poi: PoiData, anchor: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not poi.stands or poi.rows_behind <= 0:
		return cells
	var half: int = maxi(1, poi.shade_tiles)
	var north: int = anchor.y - maxi(0, poi.shade_tiles)
	for dy: int in range(1, poi.rows_behind + 1):
		for dx: int in range(-half, half + 1):
			cells.append(Vector2i(anchor.x + dx, north - dy))
	return cells


# The POI's cells: its anchor, then its shade, pick-ups and palms.
static func _cells_of(anchor: Vector2i, pieces: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [anchor]
	for cell: Vector2i in pieces["shade"]:
		if not cells.has(cell):
			cells.append(cell)
	for pickup: Dictionary in pieces["pickups"]:
		if not cells.has(pickup["cell"]):
			cells.append(pickup["cell"])
	for cell: Vector2i in pieces["palms"]:
		if not cells.has(cell):
			cells.append(cell)
	return cells


func _anchor_fits(poi: PoiData, cell: Vector2i, band: Vector2i) -> bool:
	var i: int = grid.index_of(cell)
	if _taken.has(i) or _aboard.has(i) or walk[i] < 0 or walk[i] < band.x or walk[i] > band.y:
		return false
	if not poi.anchor_terrain.is_empty() and not poi.anchor_terrain.has(terrain[i]):
		return false
	if not _placement_fits(poi.placement, cell, poi.offshore_tiles):
		return false
	if to_water[i] < poi.anchor_min_water_tiles:
		return false
	if poi.needs_shoreline_access and not _beside(cell, [T.SHALLOWS]):
		return false
	for placed: Dictionary in pois:
		if _squared(placed["anchor"], cell) < poi.min_distance_tiles * poi.min_distance_tiles:
			return false
	# la-red-fantasma: and from every starter POI (none yet while the island's own POIs are placed).
	for placed: Dictionary in starters.values():
		if _squared(placed["anchor"], cell) < poi.min_distance_tiles * poi.min_distance_tiles:
			return false
	return true


func _placement_fits(placement: DataEnums.Placement, cell: Vector2i, offshore_tiles: int = 0) -> bool:
	var i: int = grid.index_of(cell)
	match placement:
		DataEnums.Placement.ANY_LAND:
			return is_land(cell)
		DataEnums.Placement.BEACH:
			return terrain[i] == T.BEACH
		DataEnums.Placement.INTERIOR:
			return is_land(cell) and to_water[i] > shore_width
		DataEnums.Placement.SHORELINE:
			return is_land(cell) and to_water[i] == 1
		DataEnums.Placement.SHALLOWS:
			return terrain[i] == T.SHALLOWS
		# el-manglar: on the roots at the water (oysters), and beside water inside the land (a channel
		# or a pond: shallows more than CHANNEL_FROM_SEA tiles from deep water).
		DataEnums.Placement.MANGROVE_EDGE:
			return terrain[i] == T.MANGROVE and _beside(cell, [T.SHALLOWS])
		DataEnums.Placement.CHANNEL:
			return is_land(cell) and _beside_inner_water(cell)
		# la-desembocadura: on land beside brackish water (the river mouth's launch on the river's bank).
		DataEnums.Placement.LAGOON_EDGE:
			return is_land(cell) and _beside(cell, [T.BRACKISH])
		# la-piedra: on the cliff tops (the cairn, the bird colony).
		DataEnums.Placement.CLIFF_TOP:
			return terrain[i] == T.CLIFF

		# las-noventa-millas: in the shallows, a set distance from the nearest land (the piling).
		DataEnums.Placement.OFFSHORE:
			return terrain[i] == T.SHALLOWS and _to_land_at(i) == offshore_tiles
		# los-yates: on one of the painter's own cells (the yachts on their flat).
		DataEnums.Placement.BERTH:
			return sites.has(cell)
		DataEnums.Placement.WINDWARD_BEACH:
			return _windward(i)
	return false


# la-otra-mitad: whether cell index `i` lies on the beach that the hurricane's wind blows onto.
func _windward(i: int) -> bool:
	return i < windward_beach.size() and windward_beach[i] != 0


# las-noventa-millas: the Chebyshev distance in tiles from cell index `i` to the nearest land cell.
func _to_land_at(i: int) -> int:
	if _to_land.is_empty():
		var land := grid.filled(0)
		for k: int in terrain.size():
			land[k] = 1 if is_land(grid.cell_of(k)) else 0
		_to_land = grid.chebyshev_from(land)
	return _to_land[i]


# el-manglar: whether a shallows cell orthogonally beside `cell` lies more than CHANNEL_FROM_SEA
# tiles (Chebyshev) from deep water. la-desembocadura: a brackish cell (the river) counts as a
# shallows cell does; an island with no brackish water places as before.
func _beside_inner_water(cell: Vector2i) -> bool:
	if _to_deep.is_empty():
		_to_deep = grid.chebyshev_from(grid.mask_of(terrain, [T.DEEP]))
	for step: Vector2i in IslandGrid.ORTHOGONAL:
		var next: Vector2i = cell + step
		if grid.has(next) and (_at(next) == T.SHALLOWS or _at(next) == T.BRACKISH) and _to_deep[grid.index_of(next)] > CHANNEL_FROM_SEA:
			return true
	return false


func _place_poi(poi: PoiData, rng: RandomNumberGenerator) -> bool:
	var spot: Dictionary = _find_spot(poi, rng)
	if spot.is_empty():
		return false
	pois.append({"id": poi.id, "anchor": spot["anchor"], "centre": spot["centre"]})
	_take(poi, spot["pieces"])
	_keep_last_rows(poi, spot["anchor"])
	return true


# A spot for `poi` by the usual rules: {anchor, centre, pieces} for the first of up to ANCHOR_TRIES
# drawn anchors whose pieces fit and whose centre lies in its walk band, or {} when none does.
# Nothing is taken yet.
func _find_spot(poi: PoiData, rng: RandomNumberGenerator) -> Dictionary:
	var band := Vector2i(0, IslandGrid.FAR)
	if chain.poi_walk_s.has(poi.id):
		band = walk_band(chain.poi_walk_s[poi.id])
	# The band is the centre's; an anchor may sit up to the POI's reach (3 half-tiles a tile, a
	# diagonal step) either side of it.
	var slack: int = 3 * _reach(poi)
	var loose := Vector2i(maxi(0, band.x - slack), band.y + slack)
	var candidates: Array[Vector2i] = []
	# el-casco-por-dentro: a POI the painter made a place for stands there and nowhere else; only its
	# pieces are drawn again, as often as another POI's anchor is.
	if anchors.has(poi.id):
		for attempt: int in ANCHOR_TRIES:
			candidates.append(anchors[poi.id])
	else:
		for i: int in terrain.size():
			# Most of the grid is water nobody walks to: out by one look, before the rest is asked.
			if walk[i] < loose.x or walk[i] > loose.y:
				continue
			var cell: Vector2i = grid.cell_of(i)
			if _anchor_fits(poi, cell, loose):
				candidates.append(cell)
	for attempt: int in mini(ANCHOR_TRIES, candidates.size()):
		var anchor: Vector2i = candidates.pop_at(rng.randi_range(0, candidates.size() - 1))
		var pieces: Dictionary = _pieces(poi, anchor, rng)
		if pieces.is_empty():
			continue
		var centre: Vector2i = centre_of(_cells_of(anchor, pieces), grid, walk)
		var at: int = walk[grid.index_of(centre)] if centre.x >= 0 else -1
		if at < band.x or at > band.y:
			continue
		return {"anchor": anchor, "centre": centre, "pieces": pieces}
	return {}


# The POI's pieces round `anchor`, or {} when one does not fit. Nothing is taken yet.
func _pieces(poi: PoiData, anchor: Vector2i, rng: RandomNumberGenerator) -> Dictionary:
	var taken: Dictionary[int, bool] = _taken.duplicate()
	var shade: Array[Vector2i] = []
	if poi.shade_tiles >= 0:
		for dy: int in range(-poi.shade_tiles, poi.shade_tiles + 1):
			for dx: int in range(-poi.shade_tiles, poi.shade_tiles + 1):
				var cell: Vector2i = anchor + Vector2i(dx, dy)
				if not is_land(cell) or taken.has(grid.index_of(cell)) or not _reached(cell):
					return {}
				shade.append(cell)
		for cell: Vector2i in shade:
			if cell != anchor:
				taken[grid.index_of(cell)] = true
	# la-tabla: a POI's workbench stands on its anchor, so nothing of its loot is laid there. el-faro:
	# so does a standing POI's structure (the well, the lighthouse).
	# la-boya: and a POI's sign (the buoy's mast), whose glyph the island's text puts on the anchor, so
	# no stick of a later POI is laid under it and lost from the text.
	if poi.features.has(PoiData.Feature.WORKBENCH) or poi.stands or not poi.sign_es.is_empty():
		taken[grid.index_of(anchor)] = true
	# el-faro: the cells the standing structure's art covers behind its base stay clear.
	for cell: Vector2i in behind_cells(poi, anchor):
		if not grid.has(cell):
			continue
		if taken.has(grid.index_of(cell)):
			return {}
		taken[grid.index_of(cell)] = true
	var found: Array[Dictionary] = []
	# la-cantera: water drawn at a fitting (the quarry's pit) is the Well's to give, not a stack here.
	if not poi.water_item_id.is_empty() and poi.water_capacity_cups > 0 and not poi.is_drawn_water():
		found.append({
			"cell": anchor, "item_id": poi.water_item_id, "count": poi.water_capacity_cups,
			"respawn": _water_respawn(poi.water_refill), "group": poi.id, "scaling": 1.0,
		})
		taken[grid.index_of(anchor)] = true
	var grove: Array[Vector2i] = []
	var nuts: int = 0
	if poi.palm_count.y > 0:
		var count: int = rng.randi_range(poi.palm_count.x, poi.palm_count.y)
		nuts = rng.randi_range(poi.palm_coconuts.x, poi.palm_coconuts.y)
		var fits := func(cell: Vector2i) -> bool:
			return _at(cell) == poi.palm_terrain and _squared(cell, anchor) <= poi.palm_within_tiles * poi.palm_within_tiles
		grove = _pick_cells(count, poi.palm_apart_tiles, anchor, poi.palm_within_tiles, fits, taken, rng)
		if grove.size() < count:
			return {}
	for entry: SpawnEntryData in poi.loot:
		# las-plumas: kept for `place_last`; it draws no dice and takes no cell here.
		if entry.laid_last:
			continue
		var laid: Dictionary = _lay_entry(entry, poi.id, anchor, false, taken, rng)
		if not laid["ok"]:
			return {}
		found.append_array(laid["pickups"])
	return {"shade": shade, "pickups": found, "palms": grove, "coconuts": nuts, "taken": taken}


# Takes a placed POI's pieces: their cells, shade, pick-ups and palms (the first grove's POI is the
# climb's).
func _take(poi: PoiData, pieces: Dictionary) -> void:
	_taken = pieces["taken"]
	shaded.append_array(pieces["shade"])
	pickups.append_array(pieces["pickups"])
	var grove: Array[Vector2i] = pieces["palms"]
	if not grove.is_empty():
		palms.append_array(grove)
		coconuts += pieces["coconuts"]
		if climb_poi.is_empty():
			climb_poi = poi.id


static func _water_respawn(refill: PoiData.WaterRefill) -> DataEnums.RespawnTrigger:
	match refill:
		PoiData.WaterRefill.DAILY:
			return DataEnums.RespawnTrigger.DAILY
		# la-piedra: rain only falls in a squall, so a source that fills with rain fills when one ends.
		PoiData.WaterRefill.RAIN:
			return DataEnums.RespawnTrigger.SQUALL
	return DataEnums.RespawnTrigger.NEVER


# One entry's pick-ups, all its cells or none: {ok: false} when they do not fit, {ok: true,
# pickups} otherwise (none when its chance roll fails). `ambient` ignores the anchor. Marks the
# cells taken.
func _lay_entry(entry: SpawnEntryData, poi_id: StringName, anchor: Vector2i, ambient: bool, taken: Dictionary[int, bool], rng: RandomNumberGenerator) -> Dictionary:
	var laid: Array[Dictionary] = []
	if entry.kind != SpawnEntryData.Kind.ITEM:
		return {"ok": false, "pickups": laid}
	if not IslandSeeds.roll(rng, entry.chance):
		return {"ok": true, "pickups": laid}
	var units: int = rng.randi_range(entry.count.x, entry.count.y)
	if units <= 0:
		return {"ok": true, "pickups": laid}
	var per_cell: int = maxi(1, entry.per_cell)
	var cells_needed: int = ceili(float(units) / float(per_cell))
	# el-casco-por-dentro: a row that names a room lies in it, and no other row does.
	var aboard: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in rooms.get(entry.room, []):
		aboard[cell] = true
	# The walk from which a row's `far_share` starts: one look at the whole grid, not one for each cell.
	var far_from: int = ceili(entry.far_share * float(_farthest_walk())) if ambient and entry.far_share > 0.0 else 0
	var fits := func(cell: Vector2i) -> bool:
		if not entry.room.is_empty():
			return aboard.has(cell)
		if _aboard.has(grid.index_of(cell)):
			return false
		var kind: int = _at(cell)
		if entry.on_terrain.is_empty():
			if not LAND_TERRAIN.has(kind):
				return false
		elif not entry.on_terrain.has(kind):
			return false
		if not entry.beside_terrain.is_empty() and not _beside(cell, entry.beside_terrain):
			return false
		if entry.windward and not _windward(grid.index_of(cell)):
			return false
		if ambient:
			return entry.far_share <= 0.0 or walk[grid.index_of(cell)] >= far_from
		if entry.within_tiles <= 0:
			return cell == anchor
		return _squared(cell, anchor) <= entry.within_tiles * entry.within_tiles
	var cells: Array[Vector2i] = _pick_cells(cells_needed, entry.apart_tiles, anchor, -1 if ambient or not entry.room.is_empty() else entry.within_tiles, fits, taken, rng)
	# islas-grandes: a far-arm entry lays what fits; it never costs the island its attempt.
	# las-plumas: nor does a row laid last, even when nothing fits.
	if cells.size() < cells_needed and not entry.laid_last and not (ambient and entry.far_share > 0.0 and not cells.is_empty()):
		return {"ok": false, "pickups": laid}
	if cells.size() < cells_needed:
		units = per_cell * cells.size()
	var group: StringName = entry.group if not entry.group.is_empty() else poi_id
	for k: int in cells.size():
		var count: int = per_cell if k < cells.size() - 1 else units - per_cell * (cells.size() - 1)
		laid.append({
			"cell": cells[k], "item_id": entry.ref_id, "count": count, "respawn": entry.respawn,
			"group": group, "scaling": entry.party_scaling_per_extra_player,
		})
	return {"ok": true, "pickups": laid}


# Up to `count` reachable, untaken cells passing `fits`, each at least `apart` tiles from the others
# picked, by seeded draws; the cells are marked taken. `within` < 0 scans the whole grid.
func _pick_cells(count: int, apart: int, anchor: Vector2i, within: int, fits: Callable, taken: Dictionary[int, bool], rng: RandomNumberGenerator) -> Array[Vector2i]:
	var pool: Array[Vector2i] = []
	if within < 0:
		for i: int in terrain.size():
			if walk[i] < 0 or taken.has(i):
				continue
			var cell: Vector2i = grid.cell_of(i)
			if fits.call(cell):
				pool.append(cell)
	else:
		for y: int in range(anchor.y - within, anchor.y + within + 1):
			for x: int in range(anchor.x - within, anchor.x + within + 1):
				var cell := Vector2i(x, y)
				if not grid.has(cell):
					continue
				var i: int = grid.index_of(cell)
				if not taken.has(i) and walk[i] >= 0 and fits.call(cell):
					pool.append(cell)
	var picked: Array[Vector2i] = []
	while picked.size() < count and not pool.is_empty():
		var cell: Vector2i = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		picked.append(cell)
		taken[grid.index_of(cell)] = true
		if apart > 0:
			var kept: Array[Vector2i] = []
			for other: Vector2i in pool:
				if _squared(other, cell) >= apart * apart:
					kept.append(other)
			pool = kept
	return picked


# The walk (half tiles) from the first landing cell to the farthest land.
func _farthest_walk() -> int:
	var far: int = 0
	for i: int in terrain.size():
		if walk[i] > far and LAND_TERRAIN.has(terrain[i]):
			far = walk[i]
	return far


# Step 13.
func _place_ambient(rng: RandomNumberGenerator) -> void:
	for entry: SpawnEntryData in chain.ambient_resources:
		var laid: Dictionary = _lay_entry(entry, &"ambient", Vector2i.ZERO, true, _taken, rng)
		if not laid["ok"]:
			failures.append("ambient %s: no room" % entry.ref_id)
		pickups.append_array(laid["pickups"])


# Step 14: the guaranteed rows, then weighted picks until the rolled count. el-nido: a picked row
# whose carrier is there only some of the time (`chance` under 1: Vieja's ghost net, 70%) then rolls
# that chance with its own dice (`carrier_here`); when it fails the route is not offered and the
# draw goes on among the rows left, so every other island's routes stay as they were.
func _roll_routes(rng: RandomNumberGenerator) -> void:
	var rest: Array[ChainRouteEntryData] = []
	for row: ChainRouteEntryData in chain.routes:
		if row.guaranteed:
			routes.append(row.route_id)
		else:
			rest.append(row)
	var wanted: int = rng.randi_range(chain.route_count.x, chain.route_count.y)
	while routes.size() < wanted and not rest.is_empty():
		var total: int = 0
		for row: ChainRouteEntryData in rest:
			total += maxi(0, roundi(row.weight * 1000.0))
		if total <= 0:
			break
		var draw: int = rng.randi_range(0, total - 1)
		for k: int in rest.size():
			draw -= maxi(0, roundi(rest[k].weight * 1000.0))
			if draw < 0:
				if carrier_here(rest[k], rng.seed):
					routes.append(rest[k].route_id)
				rest.remove_at(k)
				break


## el-nido: whether the carrier of a picked route row is there on the island whose route dice were
## seeded with `routes_seed`: always at a `chance` of 1; otherwise one draw of dice of its own, seeded
## by the SHA-256 of the island's route seed and the route's id (never the engine's own hashing, which
## generation must not use), so the route picks themselves never move.
static func carrier_here(row: ChainRouteEntryData, routes_seed: int) -> bool:
	if row.chance >= 1.0:
		return true
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d|%s|carrier" % [routes_seed, row.route_id]).sha256_text().substr(0, 15).hex_to_int()
	return IslandSeeds.roll(rng, row.chance)


## la-red-fantasma: the step after every other, on a stage of its own (`starters`, so no earlier
## draw moves): each offered route whose chain row names a starter POI (`starter_poi_id`) gets it,
## placed by the usual POI rules (anchor, walk band, pieces) and at least its minimum distance from
## every POI and starter. A starter that fits nowhere is skipped (`starters_missed`) and its route
## stays offered: it never costs the attempt, and every cell it takes was free. la-tabla,
## el-almendron: a row with `starter_required` (the rental shack holds the boards, the beached car is
## the carrier) is taken off the island's routes instead, since that route cannot start without it.
## el-manglar: a row both guaranteed and `starter_required` (the mangrove's skiff, whose channel the
## crocodiles' nest is laid beside) fails the attempt instead, so every island of the chain has it.
## los-remos: a starter the island has already placed (the lighthouse's dock, one of its guaranteed
## standing POIs) is that POI: the route starts at its anchor, with no second copy, no cells taken and
## nothing laid again, and no draw from `rng`.
func place_starters(rng: RandomNumberGenerator) -> void:
	for route_id: StringName in routes.duplicate():
		var row: ChainRouteEntryData = _row_of(route_id)
		if row == null or row.starter_poi_id.is_empty() or starters.has(route_id) or starters_missed.has(route_id):
			continue
		var standing: Dictionary = placed_poi(row.starter_poi_id)
		if not standing.is_empty():
			starters[route_id] = {"id": row.starter_poi_id, "anchor": standing["anchor"], "centre": standing.get("centre", standing["anchor"])}
			continue
		var poi := catalog.get_entry(&"pois", row.starter_poi_id) as PoiData
		var spot: Dictionary = _find_spot(poi, rng) if poi != null else {}
		if spot.is_empty():
			starters_missed.append(route_id)
			if row.starter_required and row.guaranteed:
				failures.append("starter %s: fits nowhere, and route %s needs it" % [row.starter_poi_id, route_id])
			elif row.starter_required:
				routes.erase(route_id)
			continue
		starters[route_id] = {"id": poi.id, "anchor": spot["anchor"], "centre": spot["centre"]}
		_take(poi, spot["pieces"])
		# Its look stands on the anchor: nothing else goes there.
		_taken[grid.index_of(spot["anchor"])] = true
		_keep_last_rows(poi, spot["anchor"])


## el-escondite: the island's POIs marked `placed_last` (El Chino's hideout), in the chain's order,
## after the starters and with the POI dice where `_place_pois` left them, so they move no POI,
## starter, pick-up or route the island had. Each is placed by the usual rules and keeps at least its
## own minimum distance from every POI and starter; a required one that fits nowhere fails the
## attempt, and a rolled one that fits nowhere is counted out again.
func place_last_pois(rng: RandomNumberGenerator) -> void:
	if _last_pois.is_empty():
		return
	var missed: int = 0
	for entry: Dictionary in _last_pois:
		var poi: PoiData = entry["poi"]
		if _place_poi(poi, rng):
			continue
		if entry["required"]:
			failures.append("poi %s: fits nowhere" % poi.id)
		else:
			missed += 1
	_last_pois.clear()
	if missed > 0:
		_check_count(pois.size())


## las-plumas: the loot rows marked `laid_last` of the placed POIs, then of the starters, in placing
## order. Each goes round its POI's anchor by its own rules, on cells nothing else holds; what fits is
## laid, and a row never adds a failure. The generator calls it last, after the starters, with the
## pick-ups' dice (which nothing draws from after the ambient rows), so these rows move no POI,
## starter, pick-up or route an island already had. la-nevera: a row with dice of its own
## (`own_dice`, the tour boat's cooler) goes down after all of them, from its own seed, so it moves
## no other row laid last either.
func place_last(rng: RandomNumberGenerator) -> void:
	var own: Array[Dictionary] = []
	for row: Dictionary in _last_rows:
		var entry: SpawnEntryData = row["entry"]
		if entry.own_dice:
			own.append(row)
			continue
		var laid: Dictionary = _lay_entry(entry, row["poi_id"], row["anchor"], false, _taken, rng)
		pickups.append_array(laid["pickups"])
	for row: Dictionary in own:
		var laid: Dictionary = _lay_entry(row["entry"], row["poi_id"], row["anchor"], false, _taken, own_dice(rng.seed, row["poi_id"], row["index"]))
		pickups.append_array(laid["pickups"])


## la-nevera: the dice of a row laid last on its own (`SpawnEntryData.own_dice`): from the island's
## pick-up seed, its POI and its place among that POI's rows (`IslandSeeds.row_seed`), so no other
## row's draw moves it.
static func own_dice(pickups_seed: int, poi_id: StringName, index: int) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = IslandSeeds.row_seed(pickups_seed, poi_id, index)
	return dice


# las-plumas: keeps a POI's rows laid last, once it stands, for `place_last`.
func _keep_last_rows(poi: PoiData, anchor: Vector2i) -> void:
	for index: int in poi.loot.size():
		var entry: SpawnEntryData = poi.loot[index]
		if entry != null and entry.laid_last:
			_last_rows.append({"entry": entry, "poi_id": poi.id, "anchor": anchor, "index": index})


## los-remos: the island's own placed POI `poi_id` ({id, anchor, centre}), or {} when it placed none.
func placed_poi(poi_id: StringName) -> Dictionary:
	for placed: Dictionary in pois:
		if placed["id"] == poi_id:
			return placed
	return {}


## la-tabla: the island's workbench, the anchor of the first placed starter POI (in route order)
## whose features include WORKBENCH (the rental shack's bench), or (-1, -1) when none is.
func workbench() -> Vector2i:
	for route_id: StringName in routes:
		if not starters.has(route_id):
			continue
		var poi := catalog.get_entry(&"pois", starters[route_id]["id"]) as PoiData
		if poi != null and poi.features.has(PoiData.Feature.WORKBENCH):
			return starters[route_id]["anchor"]
	return Vector2i(-1, -1)


# The chain's route row of `route_id`, or null.
func _row_of(route_id: StringName) -> ChainRouteEntryData:
	for row: ChainRouteEntryData in chain.routes:
		if row.route_id == route_id:
			return row
	return null
