class_name IslandShapes
extends RefCounted
## reef-shapes: deals a chain's shape families to a run's islands. Pure lookups over data every
## peer ships and the run seed every peer has, so the host and a client paint the same island.
## Nothing here knows the party size.

const PATH: String = "res://resources/island_shapes.tres"
const STAGE: StringName = &"shapes"
const FACING_STAGE: StringName = &"facing"
const EVERY_STAGE: int = 1000000
## A grid whose short side is at least this share of its long side holds a quarter turn.
const SQUARE_PERCENT: int = 85
## The shortest spine kept after the fit, as a share of the shortest rolled.
const MIN_SPINE_SHARE: float = 0.85
## A scaled walk band never brings a spot that was beyond this many seconds from the landing
## nearer than it: the raft's rope stays out of the first ten seconds (island-zones).
const NEAR_FLOOR_S: float = 12.0
const HALF_WIDTH_MIN: int = 5
## cada-cayo-su-nombre: the layout meta holding the family a standard island was painted as.
const META: StringName = &"shape_id"
const HALF_WIDTH_MAX: int = 18

static var _data: IslandShapeData


## The table (loaded once). Tests may pass their own to `use`.
static func data() -> IslandShapeData:
	if _data == null:
		_data = load(PATH) as IslandShapeData
	return _data


## Tests only: reads `other` instead of the shipped file (null restores it).
static func use(other: IslandShapeData) -> void:
	_data = other


## The families of `chain_id`, in the table's order.
static func rows_of(chain_id: StringName) -> Array[IslandShapeRow]:
	var found: Array[IslandShapeRow] = []
	var table: IslandShapeData = data()
	if table != null:
		for candidate: IslandShapeRow in table.rows:
			if candidate != null and candidate.chain_id == chain_id:
				found.append(candidate)
	return found


## The run's deck: the chain's families shuffled once by the run seed (an integer Fisher-Yates
## shuffle on a SHA-256 seed, the same on every platform).
static func deck(chain_id: StringName, run_seed: int) -> Array[IslandShapeRow]:
	var cards: Array[IslandShapeRow] = rows_of(chain_id)
	var rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, 0, chain_id, 0, STAGE)
	for i: int in range(cards.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var held: IslandShapeRow = cards[i]
		cards[i] = cards[j]
		cards[j] = held
	return cards


## The family island `index` of the run is dealt. The run's islands of the chain take cards in
## journey order, each a family the run has not had yet while one holds at its stage, so the reefs
## of one run are of different families. Null for a chain with no family.
static func row(chain_id: StringName, run_seed: int, index: int) -> IslandShapeRow:
	var cards: Array[IslandShapeRow] = deck(chain_id, run_seed)
	var used: Array[IslandShapeRow] = []
	var last: IslandShapeRow = null
	var horizon: int = _horizon(chain_id)
	for at: int in range(1, index + 1):
		# Only the journey's islands of this chain take a card (past the journey every index does).
		# los-rumbos: a fork's stop takes one when its pool holds the chain, whichever way the party
		# heads there, so the deal needs no heading and stays the same on every peer. The island
		# painted always takes one, so the chain painted off its stop's pool (a fixture, a test, a
		# reef at the final bar's index) still gets a family that holds at its stage.
		if at < index and at <= Journey.island_count() and not Journey.holds(at, chain_id):
			continue
		last = _pick(cards, Journey.stage(at), used, last, horizon)
		if last != null and not used.has(last):
			used.append(last)
	return last


# The card for an island at `stage`: of the cards that hold there, one the run has not used yet,
# the one that holds for the fewest later stages first (so a card for small islands is not kept
# back for large ones), then deck order. With every held card used: one that is not `before`. A stage
# past `horizon` counts for nothing: a card held back for an island the run has not is never seen.
static func _pick(cards: Array[IslandShapeRow], stage: int, used: Array[IslandShapeRow], before: IslandShapeRow, horizon: int) -> IslandShapeRow:
	var held: Array[IslandShapeRow] = []
	for card: IslandShapeRow in cards:
		if card.stages == Vector2i.ZERO or (stage >= card.stages.x and stage <= card.stages.y):
			held.append(card)
	var best: IslandShapeRow = null
	for card: IslandShapeRow in held:
		if used.has(card):
			continue
		if best == null or mini(_last_stage(card), horizon) < mini(_last_stage(best), horizon):
			best = card
	if best != null:
		return best
	for card: IslandShapeRow in held:
		if card != before:
			return card
	return held[0] if not held.is_empty() else null


# cada-cayo-su-nombre: the last ramp stage at which the journey may hold `chain_id` (the reef: island
# 5's); every stage for a chain it holds nowhere.
static func _horizon(chain_id: StringName) -> int:
	var found: int = 0
	for at: int in range(1, Journey.island_count() + 1):
		if Journey.holds(at, chain_id):
			found = maxi(found, Journey.stage(at))
	return found if found > 0 else EVERY_STAGE


static func _last_stage(card: IslandShapeRow) -> int:
	return EVERY_STAGE if card.stages == Vector2i.ZERO else card.stages.y


## The facing island `index` of the run is dealt, 0 to 3: bit 0 mirrors the shape east to west,
## bit 1 turns it a quarter. The four are shuffled once a run and dealt in turn, so two islands
## in a row never face the same way.
static func facing(chain_id: StringName, run_seed: int, index: int) -> int:
	var cards: Array[int] = [0, 1, 2, 3]
	var rng: RandomNumberGenerator = IslandSeeds.rng_for(run_seed, 0, chain_id, 0, FACING_STAGE)
	for i: int in range(cards.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var held: int = cards[i]
		cards[i] = cards[j]
		cards[j] = held
	return cards[posmod(index, cards.size())]


## `chain` (already grown to its stage) as island `index` of the run is painted: a copy with the
## dealt family's turns and numbers and the dealt facing, or `chain` itself when the chain has no
## family.
static func at_index(chain: ChainData, run_seed: int, index: int) -> ChainData:
	return shaped(chain, row(chain.id, run_seed, index), facing(chain.id, run_seed, index))


## `chain` with `family` and `facing` applied (null: `chain` itself). The copy keeps the chain's
## id, so seeds and names do not move. A quarter turn is kept only on a grid near enough square.
static func shaped(chain: ChainData, family: IslandShapeRow, faces: int = 0) -> ChainData:
	if family == null:
		return chain
	var made := chain.duplicate() as ChainData
	made.shape_family_id = family.id
	made.shape_turns = family.turns as ChainData.ShapeTurns
	made.shape_mirror = (faces & 1) != 0
	var short: int = mini(chain.grid_size.x, chain.grid_size.y)
	var long: int = maxi(chain.grid_size.x, chain.grid_size.y)
	made.shape_transpose = (faces & 2) != 0 and family.quarter and short * 100 >= long * SQUARE_PERCENT
	# (0, 0) keeps the stage's own bend.
	if family.bend_degrees != Vector2i.ZERO:
		made.shape_bend_degrees = family.bend_degrees
	if family.span > 0.0:
		# The stage gives the grid and the land; the family gives the spine that fits them.
		var room: int = maxi(chain.grid_size.x, chain.grid_size.y) - 2 * chain.edge_margin_tiles
		var middle: float = room * family.span
		made.shape_length_tiles = Vector2i(roundi(middle * 0.94), roundi(middle * 1.06))
		made.shape_min_spine_tiles = roundi(middle * 0.94 * MIN_SPINE_SHARE)
		var land: float = (chain.land_cells.x + chain.land_cells.y) / 2.0
		var half: int = clampi(roundi(land / (2.0 * middle)) - family.width_trim, HALF_WIDTH_MIN, HALF_WIDTH_MAX)
		made.shape_half_width_tiles = Vector2i(half - 1, half + 2)
	made.far_end_walk_s = Vector2(chain.far_end_walk_s.x * family.walk_scale, chain.far_end_walk_s.y)
	if family.walk_scale != 1.0:
		var bands: Dictionary[StringName, Vector2] = {}
		for poi: StringName in chain.poi_walk_s:
			var band: Vector2 = chain.poi_walk_s[poi]
			bands[poi] = Vector2(maxf(band.x * family.walk_scale, minf(band.x, NEAR_FLOOR_S)), band.y)
		made.poi_walk_s = bands
	made.poi_spread_walk_s = chain.poi_spread_walk_s * family.walk_scale
	return made


## cada-cayo-su-nombre (island-generation "A reef's own name"): `layout`, island `index` of the run
## `run_seed` of `chain`, takes its family's name and keeps the family's id on its meta. A variant keeps
## its own name, and a family with none leaves the chain's. The island's text and hash do not change.
static func name_island(layout: IslandLayoutData, chain: ChainData, run_seed: int, index: int) -> void:
	if layout == null or chain == null or not ChainVariants.variant_id(layout).is_empty():
		return
	var family: IslandShapeRow = row(chain.id, run_seed, index)
	if family == null:
		return
	layout.set_meta(META, family.id)
	if not family.name_es.is_empty():
		layout.name_es = family.name_es
	if not family.name_en.is_empty():
		layout.name_en = family.name_en


## The family `layout` was painted as (`name_island`), or null.
static func family_of(layout: IslandLayoutData) -> IslandShapeRow:
	if layout == null or not layout.has_meta(META):
		return null
	var id := StringName(layout.get_meta(META))
	for candidate: IslandShapeRow in rows_of(IslandSource.source_id(layout)):
		if candidate.id == id:
			return candidate
	return null
