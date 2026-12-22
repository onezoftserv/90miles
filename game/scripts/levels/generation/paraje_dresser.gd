class_name ParajeDresser
extends RefCounted
## los-parajes: dresses the empty ground of a handmade island (the sandbar, the coast cay) from the
## run seed, the same on every peer; parajes-del-arrecife: and of each generated reef, once it is
## generated (`generated`). The island's own places (everything its rows already stand, and
## the ground within `keep_tiles` of them) stay exactly as drawn; the ground far from all of them gets
## parajes (ParajeData): a patch of their own ground, a landmark, what they hold, who lives there and
## sometimes a changed coast (a point grown out into the sea, a cove bitten in). Each run rolls which
## parajes, where and how, so the far side of the island is another place on every run.
##
## Every choice is an integer draw from a generator seeded through IslandSeeds (SHA-256), each stage
## and each paraje its own, and every list is walked in reading order: no engine hashing, no floats.
## The result is a new IslandLayoutData (the base is never changed): its rows rewritten, its legend
## grown with the glyphs the parajes need. ParajeText writes it as one canonical text whose SHA-256
## is the island hash.

const T := DataEnums.Terrain
const LAND: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK]
## The ground a player on foot crosses (IslandLayout.WALKABLE): land and the shallows.
const WALK: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK, T.SHALLOWS]
const WATER: Array[DataEnums.Terrain] = [T.DEEP, T.SHALLOWS, T.BRACKISH]
## The ground a paraje's roof may shade.
const ROOFED: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB]
const STEPS4: Array[Vector2i] = [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]
const STEPS8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]
## Nothing is built this close to the grid's edge.
const EDGE: int = 3
## Parajes tried at one spot before the spot is given up.
const PICK_TRIES: int = 4
## How far (tiles) a tide pool lies from its paraje's spot, and a trail may run.
const POOL_REACH: int = 4
const TRAIL_MAX: int = 10
## Glyphs a dressed layout may add, in this order (never a space, a quote or a backslash).
const ALPHABET: String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!#$%&*+,/;<=>?@[]^_`{|}()'"
const STAGE_ZONES: StringName = &"parajes_zones"
const STAGE_PICK: StringName = &"parajes_pick"
const CATALOG_TYPE: StringName = &"parajes"
## Metadata a dressed layout carries: the parajes laid ({id, site}) and the base layout's id.
const PLACED_META: StringName = &"parajes"
const BASE_META: StringName = &"paraje_base"

var base: IslandLayoutData
var rules: ParajeRulesData
var catalog: ContentCatalog
var run_seed: int = 0
var index: int = 0
## parajes-del-arrecife: cells kept like the base's markers though no glyph marks them (a generated
## island's POI anchors and centres).
var keep_cells: Array[Vector2i] = []
## Each paraje laid, in order: {id: StringName, site: Vector2i}.
var placed: Array[Dictionary] = []
## Why spots or parajes were given up (for tests and the report).
var notes: PackedStringArray = PackedStringArray()

var _built: IslandLayout
var _w: int = 0
var _h: int = 0
var _ground := PackedInt32Array()
var _base_ground := PackedInt32Array()
# Cells that hold something the base layout stands (its markers): never changed.
var _marked := PackedByteArray()
# Cells never repainted, carved or built on: the base's places and the ground round them.
var _keep := PackedByteArray()
# Cells holding something: the base's markers and every paraje piece.
var _taken := PackedByteArray()
# New pieces by cell index: {decor, pickup, sign, pool, creature, shade}.
var _pieces: Dictionary[int, Dictionary] = {}
# Base marker cells reachable on foot from the solo spawn: they must stay reachable.
var _reached_before: Array[int] = []
var _solo: int = -1


## The island `base` dressed for (`seed_value`, `island_index`), or `base` itself when it has no
## rules or no parajes fit. The result carries PLACED_META and BASE_META.
static func dress(layout: IslandLayoutData, seed_value: int, island_index: int, content: ContentCatalog) -> IslandLayoutData:
	if layout == null or layout.parajes == null or content == null:
		return layout
	var dresser := ParajeDresser.new()
	dresser.base = layout
	dresser.rules = layout.parajes
	dresser.catalog = content
	dresser.run_seed = seed_value
	dresser.index = island_index
	return dresser.run()


## The dressed island as IslandSource keeps it: the layout, its hash (ParajeText.digest, also its
## art key; empty when nothing was laid and the layout is the base) and a report {parajes, notes,
## generation_ms}.
static func island(layout: IslandLayoutData, seed_value: int, island_index: int, content: ContentCatalog) -> GeneratedIsland:
	var started: int = Time.get_ticks_usec()
	var made := GeneratedIsland.new()
	made.layout = layout
	if layout == null or layout.parajes == null or content == null:
		return made
	var dresser := ParajeDresser.new()
	dresser.base = layout
	dresser.rules = layout.parajes
	dresser.catalog = content
	dresser.run_seed = seed_value
	dresser.index = island_index
	made.layout = dresser.run()
	if made.layout != layout:
		made.island_hash = ParajeText.digest(made.layout)
		made.layout.set_meta(IslandSource.ART_KEY_META, StringName(made.island_hash))
	made.attempts = 1
	made.report = {
		"parajes": dresser.placed.duplicate(true), "notes": dresser.notes,
		"generation_ms": (Time.get_ticks_usec() - started) / 1000.0,
	}
	return made


## parajes-del-arrecife: the generated island `island` (IslandGenerator) dressed with the chain's
## `rules` for (`seed_value`, `island_index`): a new GeneratedIsland whose layout carries the parajes
## and whose hash is the dressed layout's IslandLayoutWriter digest (also its art key); its POIs,
## attempts and report are kept, the report gaining {parajes, parajes_notes, dressing_ms}. The POIs'
## anchors and centres are kept like the layout's markers. `island` itself when the seed is 0, there
## are no rules or nothing was laid.
static func generated(island: GeneratedIsland, rules: ParajeRulesData, seed_value: int, island_index: int, content: ContentCatalog) -> GeneratedIsland:
	if island == null or island.layout == null or rules == null or content == null or seed_value == 0:
		return island
	var started: int = Time.get_ticks_usec()
	var dresser := ParajeDresser.new()
	dresser.base = island.layout
	dresser.rules = rules
	dresser.catalog = content
	dresser.run_seed = seed_value
	dresser.index = island_index
	for poi: Dictionary in island.pois:
		for key: String in ["anchor", "centre"]:
			var cell: Vector2i = poi.get(key, Vector2i(-1, -1))
			if cell.x >= 0 and not dresser.keep_cells.has(cell):
				dresser.keep_cells.append(cell)
	var layout: IslandLayoutData = dresser.run()
	if layout == island.layout:
		return island
	var made := GeneratedIsland.new()
	made.layout = layout
	made.built = IslandLayout.build(layout, content)
	made.island_hash = IslandLayoutWriter.digest(layout)
	layout.set_meta(IslandSource.ART_KEY_META, StringName(made.island_hash))
	made.attempts = island.attempts
	made.fallback = island.fallback
	made.pois = island.pois.duplicate(true)
	made.report = island.report.duplicate(true)
	made.report["parajes"] = dresser.placed.duplicate(true)
	made.report["parajes_notes"] = dresser.notes
	made.report["dressing_ms"] = (Time.get_ticks_usec() - started) / 1000.0
	return made


## Runs every step and returns the dressed layout (or the base when nothing was laid).
func run() -> IslandLayoutData:
	_read()
	if _solo < 0:
		notes.append("base: no solo spawn")
		return base
	var zones_rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, index, base.id, 0, STAGE_ZONES)
	var pick_rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, index, base.id, 0, STAGE_PICK)
	var wanted: int = _wanted(zones_rng)
	var pool: Array[ParajeData] = _pool()
	var given_up: Dictionary[int, bool] = {}
	var tries: int = 0
	while placed.size() < wanted and tries < wanted * 3 and not pool.is_empty():
		tries += 1
		var spot: int = _zone_spot(zones_rng, given_up)
		if spot < 0:
			notes.append("zones: no empty ground left after %d" % placed.size())
			break
		if not _fill_zone(spot, pool, pick_rng):
			given_up[spot] = true
	if placed.is_empty():
		return base
	return _emit()


# How many parajes to lay: drawn within `zones`, or (parajes-del-arrecife, `land_per_zone` above 0)
# the land reached on foot over `land_per_zone`, or one more, kept within `zones`.
func _wanted(rng: RandomNumberGenerator) -> int:
	var low: int = maxi(0, rules.zones.x)
	var high: int = maxi(0, rules.zones.y)
	if rules.land_per_zone <= 0:
		return rng.randi_range(low, high)
	var walked: PackedInt32Array = _walk()
	var land: int = 0
	for i: int in _ground.size():
		if walked[i] >= 0 and LAND.has(_ground[i]):
			land += 1
	var count: int = land / rules.land_per_zone
	return clampi(rng.randi_range(count, count + 1), low, high)


## The parajes this island may roll, sorted by id: those naming its layout or (parajes-del-arrecife)
## the chain that generated it; una-vez-por-viaje: of a chain's once-a-run parajes, those the run deals to
## this island.
func _pool() -> Array[ParajeData]:
	var found: Array[ParajeData] = []
	var chain_id: StringName = StringName(base.get_meta(IslandLayoutWriter.CHAIN_META, &""))
	var hand: Array[StringName] = ParajeDeck.dealt(chain_id, run_seed, index, catalog)
	for id: StringName in catalog.list_ids(CATALOG_TYPE):
		if not rules.pool.is_empty() and not rules.pool.has(id):
			continue
		var paraje := catalog.get_entry(CATALOG_TYPE, id) as ParajeData
		if paraje == null or paraje.weight <= 0.0:
			continue
		if paraje.layout_ids.has(base.id):
			found.append(paraje)
		elif not chain_id.is_empty() and paraje.chain_ids.has(chain_id) and (not paraje.once_per_run or hand.has(id)):
			found.append(paraje)
	return found


# --- reading -------------------------------------------------------------------------


func _read() -> void:
	_built = IslandLayout.build(base, catalog)
	_w = _built.size.x
	_h = _built.size.y
	_ground.resize(_w * _h)
	_marked.resize(_w * _h)
	_marked.fill(0)
	for y: int in _h:
		for x: int in _w:
			_ground[y * _w + x] = _built.terrain.terrain_at(Vector2i(x, y))
	_base_ground = _ground.duplicate()
	var plain: Dictionary[String, bool] = _plain_glyphs(base)
	for y: int in base.rows.size():
		var row: String = base.rows[y]
		for x: int in mini(row.length(), _w):
			if not plain.has(row[x]):
				_marked[y * _w + x] = 1
	for cell: Vector2i in keep_cells:
		if _inside(cell):
			_marked[_at(cell)] = 1
	# la-red-fantasma: a route's starter POI stands at its anchor, written as a `start` line and not as
	# a glyph, so it is kept like one.
	for route_id: StringName in base.route_starts:
		var start: Vector2i = base.route_starts[route_id]
		if _inside(start):
			_marked[_at(start)] = 1
	_taken = _marked.duplicate()
	_keep.resize(_w * _h)
	_keep.fill(0)
	var reach: int = maxi(0, rules.keep_tiles)
	for i: int in _marked.size():
		if _marked[i] == 0:
			continue
		var cell := Vector2i(i % _w, i / _w)
		for dy: int in range(-reach, reach + 1):
			for dx: int in range(-reach, reach + 1):
				var near: Vector2i = cell + Vector2i(dx, dy)
				if _inside(near):
					_keep[_at(near)] = 1
	if _built.solo_spawn.x >= 0:
		_solo = _at(_built.solo_spawn)
	var walked: PackedInt32Array = _walk()
	for i: int in _marked.size():
		if _marked[i] == 1 and walked[i] >= 0:
			_reached_before.append(i)


## Glyphs of `layout` that stand for bare ground: in its legend and no marker, pick-up, sign, decor,
## shade or creature glyph.
static func _plain_glyphs(layout: IslandLayoutData) -> Dictionary[String, bool]:
	var used: String = layout.palm_glyph + layout.workbench_glyph + layout.solo_spawn_glyph + layout.coop_spawn_glyphs
	used += layout.tide_pool_glyph + layout.raft_site_glyph + layout.drink_glyph + layout.chest_glyph + layout.shade_glyphs
	for glyph: String in layout.decor_glyphs:
		used += glyph
	for glyph: String in layout.creature_glyphs:
		used += glyph
	for sign_data: IslandSignData in layout.signs:
		used += sign_data.glyph
	for entry: IslandGlyphData in layout.pickups:
		used += entry.glyph
	var plain: Dictionary[String, bool] = {}
	for glyph: String in layout.terrain_glyphs:
		if not used.contains(glyph):
			plain[glyph] = true
	return plain


# --- zones ---------------------------------------------------------------------------


# The next zone's spot: a land cell reached on foot, clear of every kept cell, at least
# `empty_tiles` of walking from anything standing and `apart_tiles` from every paraje laid, drawn by
# weight, the emptier the likelier (each cell weighs one plus its steps past `empty_tiles`), in
# reading order. -1 when none is left.
func _zone_spot(rng: RandomNumberGenerator, given_up: Dictionary[int, bool]) -> int:
	var walked: PackedInt32Array = _walk()
	var gap: PackedInt32Array = _gap()
	var apart2: int = rules.apart_tiles * rules.apart_tiles
	var best: Array[int] = []
	for i: int in _ground.size():
		if given_up.has(i) or _keep[i] == 1 or _taken[i] == 1 or walked[i] < 0 or not LAND.has(_ground[i]):
			continue
		if gap[i] < rules.empty_tiles or not _clear_of_edge(i):
			continue
		var cell := Vector2i(i % _w, i / _w)
		var far_enough: bool = true
		for laid: Dictionary in placed:
			var d: Vector2i = cell - (laid["site"] as Vector2i)
			if d.x * d.x + d.y * d.y < apart2:
				far_enough = false
				break
		if far_enough:
			best.append(i)
	if best.is_empty():
		return -1
	var total: int = 0
	for i: int in best:
		total += 1 + gap[i] - rules.empty_tiles
	var draw: int = rng.randi_range(0, total - 1)
	for i: int in best:
		draw -= 1 + gap[i] - rules.empty_tiles
		if draw < 0:
			return i
	return best.back()


# Picks a paraje for the zone at `spot` by weight among those with a site near it, and lays it; on a
# failed lay the next pick is drawn among the rest. Whether one was laid.
func _fill_zone(spot: int, pool: Array[ParajeData], rng: RandomNumberGenerator) -> bool:
	var fitting: Array[ParajeData] = []
	var sites: Dictionary[StringName, int] = {}
	var walked: PackedInt32Array = _walk()
	var shore: PackedInt32Array = _to_water()
	for paraje: ParajeData in pool:
		if _used(paraje.id):
			continue
		var site: int = _site_for(paraje, spot, walked, shore)
		if site >= 0:
			fitting.append(paraje)
			sites[paraje.id] = site
	for attempt: int in PICK_TRIES:
		if fitting.is_empty():
			break
		var total: int = 0
		for paraje: ParajeData in fitting:
			total += maxi(1, roundi(paraje.weight * 1000.0))
		var draw: int = rng.randi_range(0, total - 1)
		var chosen: int = 0
		for k: int in fitting.size():
			draw -= maxi(1, roundi(fitting[k].weight * 1000.0))
			if draw < 0:
				chosen = k
				break
		var paraje: ParajeData = fitting.pop_at(chosen)
		if _lay(paraje, sites[paraje.id], placed.size()):
			return true
		notes.append("%s: did not fit at %s" % [paraje.id, _cell(sites[paraje.id])])
	return false


func _used(paraje_id: StringName) -> bool:
	for laid: Dictionary in placed:
		if laid["id"] == paraje_id:
			return true
	return false


# The cell nearest `spot` (within `site_tiles`) where `paraje` can stand: land reached on foot, not
# kept or taken, its ground once painted one the paraje stands on, as near the water as it asks.
# -1 when there is none.
func _site_for(paraje: ParajeData, spot: int, walked: PackedInt32Array, shore: PackedInt32Array) -> int:
	var centre: Vector2i = _cell(spot)
	var reach: int = maxi(0, rules.site_tiles)
	var best: int = -1
	var best_d: int = 1 << 30
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell: Vector2i = centre + Vector2i(dx, dy)
			if not _inside(cell):
				continue
			var i: int = _at(cell)
			if _keep[i] == 1 or _taken[i] == 1 or walked[i] < 0 or not LAND.has(_ground[i]) or not _clear_of_edge(i):
				continue
			var final_ground: int = _ground[i]
			if paraje.ground_cells.y > 0 and paraje.ground_over.has(_ground[i]):
				final_ground = paraje.ground
			if not paraje.anchor_terrain.has(final_ground):
				continue
			if shore[i] < paraje.shore_tiles.x or shore[i] > paraje.shore_tiles.y:
				continue
			var d: int = dx * dx + dy * dy
			if d < best_d or d == best_d and i < best:
				best_d = d
				best = i
	return best


# --- laying one paraje -----------------------------------------------------------------


# Lays `paraje` at `site` (zone number `zone`): the coast change, the ground, the landmark, the
# marks, the trail, the shade, the tide pools, the sign, the loot and the creatures, each from the
# paraje's own generator. Checked: the site and every piece are reached on foot from the solo spawn,
# and every base place reached before still is. On a failed check everything is put back.
func _lay(paraje: ParajeData, site: int, zone: int) -> bool:
	var saved_ground: PackedInt32Array = _ground.duplicate()
	var saved_taken: PackedByteArray = _taken.duplicate()
	var saved_pieces: Dictionary[int, Dictionary] = _pieces.duplicate(true)
	var rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, index, base.id, zone, StringName("paraje_%s" % paraje.id))
	var mine: Array[int] = [site]
	match paraje.coast:
		ParajeData.Coast.SPIT:
			_grow_spit(paraje, site, rng)
		ParajeData.Coast.COVE:
			_bite_cove(paraje, site, rng)
	if paraje.ground_cells.y > 0:
		_paint_ground(paraje, site, rng)
	_ring_shallows()
	_taken[site] = 1
	if not paraje.landmark_id.is_empty():
		_piece(site)["decor"] = paraje.landmark_id
	var walked: PackedInt32Array = _walk()
	if walked[site] < 0 or not LAND.has(_ground[site]):
		return _undo(saved_ground, saved_taken, saved_pieces)
	if paraje.shade_tiles >= 0:
		for i: int in _square(site, paraje.shade_tiles):
			# Never on rock: shaded rock reads as a cave (TideBand.cave_cells).
			if not ROOFED.has(_ground[i]) or i != site and (_taken[i] == 1 or _keep[i] == 1):
				continue
			_piece(i)["shade"] = true
			_taken[i] = 1
			mine.append(i)
	for mark_id: StringName in paraje.marks:
		var cell: int = _free_near(site, paraje.marks_within_tiles, LAND, [], walked, rng)
		if cell >= 0:
			_piece(cell)["decor"] = mark_id
			_taken[cell] = 1
			mine.append(cell)
	if not paraje.trail_id.is_empty():
		for i: int in _trail(site):
			_piece(i)["decor"] = paraje.trail_id
			_taken[i] = 1
			mine.append(i)
	var pools: int = rng.randi_range(paraje.tide_pools.x, paraje.tide_pools.y) if paraje.tide_pools.y > 0 else 0
	for k: int in pools:
		var cell: int = _free_near(site, POOL_REACH, [T.SHALLOWS], [T.ROCK, T.BEACH, T.DUNE, T.SCRUB], walked, rng)
		if cell < 0:
			break
		_piece(cell)["pool"] = true
		_taken[cell] = 1
		mine.append(cell)
	if not paraje.sign_es.is_empty():
		var cell: int = _free_near(site, 2, LAND, [], walked, rng)
		if cell >= 0:
			_piece(cell)["sign"] = {"look": paraje.sign_look, "es": paraje.sign_on(run_seed, index, "es"), "en": paraje.sign_on(run_seed, index, "en")}
			_taken[cell] = 1
			mine.append(cell)
	for entry: SpawnEntryData in paraje.loot:
		mine.append_array(_lay_entry(entry, paraje, site, walked, rng, false))
	for entry: SpawnEntryData in paraje.creatures:
		mine.append_array(_lay_entry(entry, paraje, site, walked, rng, true))
	walked = _walk()
	for i: int in mine:
		if walked[i] < 0:
			return _undo(saved_ground, saved_taken, saved_pieces)
	for i: int in _reached_before:
		if walked[i] < 0:
			return _undo(saved_ground, saved_taken, saved_pieces)
	placed.append({"id": paraje.id, "site": _cell(site)})
	return true


func _undo(ground: PackedInt32Array, taken: PackedByteArray, pieces: Dictionary[int, Dictionary]) -> bool:
	_ground = ground
	_taken = taken
	_pieces = pieces
	return false


func _piece(i: int) -> Dictionary:
	if not _pieces.has(i):
		_pieces[i] = {}
	return _pieces[i]


# An ITEM (or, with `creature`, a CREATURE) entry's cells round the site: its chance rolled, its
# units drawn, `per_cell` to a cell, on its ground, beside what it asks, within its reach and apart
# from each other. Lays what fits; returns the cells.
func _lay_entry(entry: SpawnEntryData, paraje: ParajeData, site: int, walked: PackedInt32Array, rng: RandomNumberGenerator, creature: bool) -> Array[int]:
	var laid: Array[int] = []
	var kind: SpawnEntryData.Kind = SpawnEntryData.Kind.CREATURE if creature else SpawnEntryData.Kind.ITEM
	if entry == null or entry.kind != kind:
		return laid
	if not IslandSeeds.roll(rng, entry.chance):
		return laid
	var units: int = rng.randi_range(entry.count.x, entry.count.y)
	if units <= 0:
		return laid
	var per_cell: int = 1 if creature else maxi(1, entry.per_cell)
	var cells_needed: int = ceili(float(units) / float(per_cell))
	var ground: Array[DataEnums.Terrain] = []
	ground.assign(entry.on_terrain if not entry.on_terrain.is_empty() else LAND)
	var reach: int = maxi(0, entry.within_tiles)
	var candidates: Array[int] = []
	for i: int in _square(site, reach):
		if _taken[i] == 1 or _keep[i] == 1 or walked[i] < 0 or not ground.has(_ground[i]):
			continue
		if not entry.beside_terrain.is_empty() and not _beside(i, entry.beside_terrain):
			continue
		candidates.append(i)
	var apart2: int = entry.apart_tiles * entry.apart_tiles
	var group: StringName = entry.group if not entry.group.is_empty() else paraje.id
	var left: int = units
	while laid.size() < cells_needed and not candidates.is_empty():
		var i: int = candidates.pop_at(rng.randi_range(0, candidates.size() - 1))
		var count: int = mini(per_cell, left)
		left -= count
		laid.append(i)
		_taken[i] = 1
		if creature:
			_piece(i)["creature"] = entry.ref_id
		else:
			_piece(i)["pickup"] = {
				"item_id": entry.ref_id, "count": count, "respawn": entry.respawn, "group": group,
				"scaling": entry.party_scaling_per_extra_player,
			}
		if apart2 > 0:
			var kept: Array[int] = []
			for other: int in candidates:
				var d: Vector2i = _cell(other) - _cell(i)
				if d.x * d.x + d.y * d.y >= apart2:
					kept.append(other)
			candidates = kept
	return laid


# A free cell of `ground` within `reach` of `site` (beside one of `beside` when it lists any), drawn
# among the four nearest; -1 when there is none.
func _free_near(site: int, reach: int, ground: Array, beside: Array, walked: PackedInt32Array, rng: RandomNumberGenerator) -> int:
	var found: Array[int] = []
	for i: int in _square(site, reach):
		if i == site or _taken[i] == 1 or _keep[i] == 1 or not ground.has(_ground[i]):
			continue
		if walked[i] < 0 and not WATER.has(_ground[i]):
			continue
		if not beside.is_empty() and not _beside(i, beside):
			continue
		found.append(i)
	if found.is_empty():
		return -1
	var from: Vector2i = _cell(site)
	found.sort_custom(func(a: int, b: int) -> bool:
		var da: int = _d2(_cell(a), from)
		var db: int = _d2(_cell(b), from)
		return da < db or da == db and a < b)
	return found[rng.randi_range(0, mini(4, found.size()) - 1)]


# The cells from the site to the nearest water, the site and the water left out, at most TRAIL_MAX,
# stopping at the first one kept or taken.
func _trail(site: int) -> Array[int]:
	var came: Dictionary[int, int] = {site: -1}
	var queue: Array[int] = [site]
	var head: int = 0
	var reached: int = -1
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		if WATER.has(_ground[i]):
			reached = i
			break
		for step: Vector2i in STEPS4:
			var next: Vector2i = _cell(i) + step
			if not _inside(next):
				continue
			var n: int = _at(next)
			if not came.has(n):
				came[n] = i
				queue.append(n)
	var path: Array[int] = []
	if reached < 0:
		return path
	var at: int = came[reached]
	while at >= 0 and at != site:
		path.push_front(at)
		at = came[at]
	var trail: Array[int] = []
	for i: int in path:
		if trail.size() >= TRAIL_MAX or _taken[i] == 1 or _keep[i] == 1 or not LAND.has(_ground[i]):
			break
		trail.append(i)
	return trail


# --- coast and ground ------------------------------------------------------------------


# A point of the paraje's coast ground grown out to sea from the shore nearest the site: two cells
# wide, tapering at its tip, swinging a cell aside now and then, never closer than two tiles to other
# land and never into the grid's edge. Gives up quietly when the sea is not open there.
func _grow_spit(paraje: ParajeData, site: int, rng: RandomNumberGenerator) -> void:
	var out: Vector2i = Vector2i.ZERO
	var shore: Vector2i = _cell(site)
	var nearest: int = 1 << 30
	for step: Vector2i in STEPS4:
		var at: Vector2i = _cell(site)
		for k: int in range(1, 7):
			at += step
			if not _inside(at):
				break
			var g: int = _ground[_at(at)]
			if g == T.DEEP or g == T.SHALLOWS:
				if k < nearest:
					nearest = k
					out = step
					shore = at - step
				break
			if not LAND.has(g):
				break
	if out == Vector2i.ZERO:
		return
	var side := Vector2i(out.y, out.x)
	var target: int = rng.randi_range(paraje.coast_cells.x, paraje.coast_cells.y)
	var length: int = maxi(2, target / 2)
	var spit: Dictionary[int, bool] = {}
	var root: Vector2i = shore
	var p: Vector2i = shore + out
	for s: int in length:
		var cells: Array[Vector2i] = [p]
		if s < length - 2:
			cells.append(p + side)
		var ok: bool = true
		for cell: Vector2i in cells:
			if not _spit_cell_fits(cell, spit, root):
				ok = false
				break
		if not ok:
			break
		for cell: Vector2i in cells:
			spit[_at(cell)] = true
		if s % 3 == 2:
			var swing: int = rng.randi_range(0, 2)
			if swing == 1:
				p += side
			elif swing == 2:
				p -= side
		p += out
	for i: int in spit:
		_ground[i] = paraje.coast_terrain


func _spit_cell_fits(cell: Vector2i, spit: Dictionary[int, bool], root: Vector2i) -> bool:
	if not _inside(cell) or not _clear_of_edge(_at(cell), EDGE + 2):
		return false
	var i: int = _at(cell)
	if _keep[i] == 1 or _taken[i] == 1 or (_ground[i] != T.DEEP and _ground[i] != T.SHALLOWS):
		return false
	for dy: int in range(-2, 3):
		for dx: int in range(-2, 3):
			var near: Vector2i = cell + Vector2i(dx, dy)
			if not _inside(near):
				return false
			var n: int = _at(near)
			if spit.has(n) or not LAND.has(_ground[n]):
				continue
			if maxi(absi(near.x - root.x), absi(near.y - root.y)) <= 2:
				continue
			return false
	return true


# A cove of shallows bitten into the shore nearest the site: grown cell by cell from a shore cell
# into the land, never into kept or taken ground, never within a tile of the site.
func _bite_cove(paraje: ParajeData, site: int, rng: RandomNumberGenerator) -> void:
	var from: Vector2i = _cell(site)
	var shores: Array[int] = []
	for i: int in _square(site, 6):
		if _keep[i] == 1 or _taken[i] == 1 or not LAND.has(_ground[i]) or _d2(_cell(i), from) <= 2:
			continue
		if _beside(i, [T.SHALLOWS, T.DEEP]):
			shores.append(i)
	if shores.is_empty():
		return
	shores.sort_custom(func(a: int, b: int) -> bool:
		var da: int = _d2(_cell(a), from)
		var db: int = _d2(_cell(b), from)
		return da < db or da == db and a < b)
	var start: int = shores[rng.randi_range(0, mini(3, shores.size()) - 1)]
	var target: int = rng.randi_range(paraje.coast_cells.x, paraje.coast_cells.y)
	var bitten: Array[int] = [start]
	var seen: Dictionary[int, bool] = {start: true}
	var frontier: Array[int] = []
	_add_frontier(start, frontier, seen)
	while bitten.size() < target and not frontier.is_empty():
		var i: int = frontier.pop_at(rng.randi_range(0, frontier.size() - 1))
		if _keep[i] == 1 or _taken[i] == 1 or not LAND.has(_ground[i]) or _d2(_cell(i), from) <= 2 or not _clear_of_edge(i):
			continue
		bitten.append(i)
		_add_frontier(i, frontier, seen)
	for i: int in bitten:
		_ground[i] = T.SHALLOWS


# The paraje's ground in a patch grown cell by cell from the site over the ground it may cover.
func _paint_ground(paraje: ParajeData, site: int, rng: RandomNumberGenerator) -> void:
	var target: int = rng.randi_range(paraje.ground_cells.x, paraje.ground_cells.y)
	var painted: int = 0
	var seen: Dictionary[int, bool] = {site: true}
	var frontier: Array[int] = []
	if paraje.ground_over.has(_ground[site]):
		_ground[site] = paraje.ground
		painted += 1
	_add_frontier(site, frontier, seen)
	while painted < target and not frontier.is_empty():
		var i: int = frontier.pop_at(rng.randi_range(0, frontier.size() - 1))
		if _keep[i] == 1 or _taken[i] == 1 or not paraje.ground_over.has(_ground[i]) or not _clear_of_edge(i):
			continue
		_ground[i] = paraje.ground
		painted += 1
		_add_frontier(i, frontier, seen)


func _add_frontier(i: int, frontier: Array[int], seen: Dictionary[int, bool]) -> void:
	for step: Vector2i in STEPS4:
		var next: Vector2i = _cell(i) + step
		if not _inside(next):
			continue
		var n: int = _at(next)
		if not seen.has(n):
			seen[n] = true
			frontier.append(n)


# Every deep cell touching land (8 ways) becomes shallows: land always has its ring of shallows.
func _ring_shallows() -> void:
	var to_shallow: Array[int] = []
	for i: int in _ground.size():
		if _ground[i] != T.DEEP:
			continue
		var cell: Vector2i = _cell(i)
		for step: Vector2i in STEPS8:
			var near: Vector2i = cell + step
			if _inside(near) and LAND.has(_ground[_at(near)]):
				to_shallow.append(i)
				break
	for i: int in to_shallow:
		_ground[i] = T.SHALLOWS


# --- measures --------------------------------------------------------------------------


# Steps on foot from the solo spawn over land and shallows (4 ways); -1 where it cannot walk.
func _walk() -> PackedInt32Array:
	var sources: Array[int] = []
	if _solo >= 0:
		sources.append(_solo)
	return _bfs(sources, WALK)


# Steps on foot from the nearest thing standing (the base's markers and every paraje piece).
func _gap() -> PackedInt32Array:
	var sources: Array[int] = []
	for i: int in _taken.size():
		if _taken[i] == 1:
			sources.append(i)
	return _bfs(sources, WALK)


func _bfs(sources: Array[int], passable: Array[DataEnums.Terrain]) -> PackedInt32Array:
	var dist := PackedInt32Array()
	dist.resize(_ground.size())
	dist.fill(-1)
	var queue := PackedInt32Array()
	for i: int in sources:
		dist[i] = 0
		queue.append(i)
	var head: int = 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		var x: int = i % _w
		var y: int = i / _w
		for step: Vector2i in STEPS4:
			var nx: int = x + step.x
			var ny: int = y + step.y
			if nx < 0 or ny < 0 or nx >= _w or ny >= _h:
				continue
			var n: int = ny * _w + nx
			if dist[n] >= 0 or not passable.has(_ground[n]):
				continue
			dist[n] = dist[i] + 1
			queue.append(n)
	return dist


# Tiles (Chebyshev) from each cell to the nearest water.
func _to_water() -> PackedInt32Array:
	var dist := PackedInt32Array()
	dist.resize(_ground.size())
	dist.fill(-1)
	var queue := PackedInt32Array()
	for i: int in _ground.size():
		if WATER.has(_ground[i]):
			dist[i] = 0
			queue.append(i)
	var head: int = 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		var cell: Vector2i = _cell(i)
		for step: Vector2i in STEPS8:
			var near: Vector2i = cell + step
			if not _inside(near):
				continue
			var n: int = _at(near)
			if dist[n] < 0:
				dist[n] = dist[i] + 1
				queue.append(n)
	return dist


func _square(site: int, reach: int) -> Array[int]:
	var cells: Array[int] = []
	var centre: Vector2i = _cell(site)
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell: Vector2i = centre + Vector2i(dx, dy)
			if _inside(cell):
				cells.append(_at(cell))
	return cells


func _beside(i: int, kinds: Array) -> bool:
	var cell: Vector2i = _cell(i)
	for step: Vector2i in STEPS4:
		var next: Vector2i = cell + step
		if _inside(next) and kinds.has(_ground[_at(next)]):
			return true
	return false


func _clear_of_edge(i: int, margin: int = EDGE) -> bool:
	var x: int = i % _w
	var y: int = i / _w
	return x >= margin and y >= margin and x < _w - margin and y < _h - margin


func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < _w and cell.y < _h


func _at(cell: Vector2i) -> int:
	return cell.y * _w + cell.x


func _cell(i: int) -> Vector2i:
	return Vector2i(i % _w, i / _w)


static func _d2(a: Vector2i, b: Vector2i) -> int:
	var d: Vector2i = a - b
	return d.x * d.x + d.y * d.y


# --- writing the layout ----------------------------------------------------------------


# The dressed layout: a copy of the base whose rows carry the new ground and pieces, with a glyph for
# every new (ground, shade, piece) and the base's own glyphs for every cell that did not change.
func _emit() -> IslandLayoutData:
	var layout: IslandLayoutData = base.duplicate(false) as IslandLayoutData
	var terrain_glyphs: Dictionary[String, DataEnums.Terrain] = base.terrain_glyphs.duplicate()
	var shade_glyphs: String = base.shade_glyphs
	var pickups: Array[IslandGlyphData] = base.pickups.duplicate()
	var signs: Array[IslandSignData] = base.signs.duplicate()
	var decor_glyphs: Dictionary[String, StringName] = base.decor_glyphs.duplicate()
	var creature_glyphs: Dictionary[String, StringName] = base.creature_glyphs.duplicate()
	var tide_pool_glyph: String = base.tide_pool_glyph
	var free: Array[String] = []
	for k: int in ALPHABET.length():
		if not terrain_glyphs.has(ALPHABET[k]):
			free.append(ALPHABET[k])
	var plain_of: Dictionary[int, String] = {}
	var plain: Dictionary[String, bool] = _plain_glyphs(base)
	var plain_sorted: Array[String] = []
	plain_sorted.assign(plain.keys())
	plain_sorted.sort()
	for glyph: String in plain_sorted:
		var terrain_id: int = base.terrain_glyphs[glyph]
		if not plain_of.has(terrain_id):
			plain_of[terrain_id] = glyph
	var glyph_of: Dictionary[String, String] = {}
	var rows := PackedStringArray()
	for y: int in _h:
		var row: String = ""
		var base_row: String = base.rows[y]
		for x: int in _w:
			var i: int = y * _w + x
			var piece: Dictionary = _pieces.get(i, {})
			if piece.is_empty() and _ground[i] == _base_ground[i]:
				row += base_row[x]
				continue
			if piece.is_empty() and _marked[i] == 0:
				if not plain_of.has(_ground[i]):
					if free.is_empty():
						push_error("los-parajes: out of glyphs dressing %s" % base.id)
						return base
					var fresh: String = free.pop_front()
					plain_of[_ground[i]] = fresh
					terrain_glyphs[fresh] = _ground[i] as DataEnums.Terrain
				row += plain_of[_ground[i]]
				continue
			if piece.get("pool", false) and not tide_pool_glyph.is_empty():
				# One tide-pool glyph per layout: a new pool reuses the base's.
				row += tide_pool_glyph
				continue
			var key: String = _key(_ground[i], piece)
			if not glyph_of.has(key):
				if free.is_empty():
					push_error("los-parajes: out of glyphs dressing %s" % base.id)
					return base
				var glyph: String = free.pop_front()
				glyph_of[key] = glyph
				terrain_glyphs[glyph] = _ground[i] as DataEnums.Terrain
				if piece.get("shade", false):
					shade_glyphs += glyph
				if piece.has("decor"):
					decor_glyphs[glyph] = piece["decor"]
				if piece.has("creature"):
					creature_glyphs[glyph] = piece["creature"]
				if piece.get("pool", false):
					tide_pool_glyph = glyph
				if piece.has("sign"):
					var sign_data := IslandSignData.new()
					sign_data.glyph = glyph
					sign_data.look = piece["sign"]["look"]
					sign_data.text_es = piece["sign"]["es"]
					sign_data.text_en = piece["sign"]["en"]
					signs.append(sign_data)
				if piece.has("pickup"):
					var spec: Dictionary = piece["pickup"]
					var entry := IslandGlyphData.new()
					entry.glyph = glyph
					entry.item_id = spec["item_id"]
					entry.count = spec["count"]
					entry.respawn = spec["respawn"]
					entry.group = spec["group"]
					entry.party_scaling_per_extra_player = spec["scaling"]
					pickups.append(entry)
			row += glyph_of[key]
		rows.append(row)
	layout.rows = rows
	layout.terrain_glyphs = terrain_glyphs
	layout.shade_glyphs = shade_glyphs
	layout.pickups = pickups
	layout.signs = signs
	layout.decor_glyphs = decor_glyphs
	layout.creature_glyphs = creature_glyphs
	layout.tide_pool_glyph = tide_pool_glyph
	# Every note the base carries (a generated island's chain and climb) goes with it.
	for key: StringName in base.get_meta_list():
		layout.set_meta(key, base.get_meta(key))
	layout.set_meta(PLACED_META, placed.duplicate(true))
	layout.set_meta(BASE_META, base.id)
	# The shelter art stands over the base's own roof, never a camp's.
	layout.set_meta(IslandLayout.SHELTER_META, base.get_meta(IslandLayout.SHELTER_META, base.shade_glyphs))
	return layout


# One glyph per distinct (ground, shade, pool, decor, creature, pick-up, sign).
static func _key(ground: int, piece: Dictionary) -> String:
	var pickup: Dictionary = piece.get("pickup", {})
	var sign_entry: Dictionary = piece.get("sign", {})
	return "%d|%d|%d|%s|%s|%s|%s|%d|%d|%.4f|%s|%s" % [
		ground, 1 if piece.get("shade", false) else 0, 1 if piece.get("pool", false) else 0,
		piece.get("decor", &""), piece.get("creature", &""), pickup.get("item_id", &""), pickup.get("group", &""),
		pickup.get("count", 0), pickup.get("respawn", 0), pickup.get("scaling", 1.0),
		sign_entry.get("look", &""), (String(sign_entry.get("es", "")) + "|" + String(sign_entry.get("en", ""))).sha256_text(),
	]
