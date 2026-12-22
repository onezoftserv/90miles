class_name StructureArt
extends RefCounted
## The pure rules of the structure looks (art-pass "Palms", "Camp structures", "Raft site and
## raft"; design.md D18, T8-T10): which frame a structure shows for the state its peer holds, and
## where a frame stands. No node: the looks read their structure's fields every frame and pass
## them in, so every peer draws the same picture from the state it has.

## A palm draws at most this many coconuts, however many it holds.
const MAX_COCONUTS_SHOWN: int = 3
## The bit of its cell's hash a palm's look starts from (art-prop-polish D4). The terrain's picks
## start from bit 1; a palm starts from bit 8, so its look does not follow its ground tile's, and the
## sandbar and the coast cay each get a mix of looks (design.md Build notes).
const PALM_LOOK_SHIFT: int = 8

const FIRE_LIT: StringName = &"lit"
const FIRE_OUT: StringName = &"out"
const CATCHER_EMPTY: StringName = &"empty"
const CATCHER_WATER: StringName = &"water"
## A build site's stages: nothing deposited, any deposit, half the work done.
const SITE_MARKED: StringName = &"marked"
const SITE_MATERIALS: StringName = &"materials"
const SITE_HALF_BUILT: StringName = &"half_built"
const SITE_HALF_PROGRESS: float = 0.5
const RAFT_WHOLE: StringName = &"whole"
const RAFT_WORN: StringName = &"worn"
const RAFT_BREAKING: StringName = &"breaking"
## Above it a raft is whole; above RAFT_BREAKING_MAX and up to it, worn (design.md T8).
const RAFT_WORN_MAX: float = 66.0
const RAFT_BREAKING_MAX: float = 33.0
## The cells the raft's picture covers from its site, toward the land and away from us, and how many rows
## south of its site it may lie (`land_drop`).
const RAFT_COLUMNS: int = 6
const RAFT_ROWS: int = 3
const DROP_ROWS: int = 2
## Where a raft is built, and land with bushes or trees on it, no bed for one while the other side is open.
const SANDS: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SHINGLE]
const BUSHES: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.MANGROVE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CASUARINA,
]
## el-cajon, art: the cajón shut and empty, holding something, every slot used; the fogón burns as
## a fire does (FIRE_LIT, FIRE_OUT).
const LOCKER_EMPTY: StringName = &"empty"
const LOCKER_STOCKED: StringName = &"stocked"
const LOCKER_FULL: StringName = &"full"
## No frame: nothing is drawn (a raft at 0, a drink spot).
const NO_FRAME: StringName = &""

## What a structure node is drawn as (StructureArtData keys its stills and shadows by these).
const KIND_PALM: StringName = &"palm"
const KIND_WORKBENCH: StringName = &"workbench"
const KIND_FIRE: StringName = &"fire"
const KIND_RAIN_CATCHER: StringName = &"rain_catcher"
const KIND_STAKE: StringName = &"stake"
const KIND_RAFT_SITE: StringName = &"raft_site"
const KIND_RAFT: StringName = &"raft"
const KIND_SIGN: StringName = &"island_sign"
const KIND_LOCKER: StringName = &"raft_locker"
const KIND_STOVE: StringName = &"raft_stove"
const KINDS: Array[StringName] = [
	KIND_PALM, KIND_WORKBENCH, KIND_FIRE, KIND_RAIN_CATCHER, KIND_STAKE, KIND_RAFT_SITE, KIND_RAFT, KIND_SIGN,
	KIND_LOCKER, KIND_STOVE,
]


static func coconuts_shown(coconuts: int) -> int:
	return clampi(coconuts, 0, MAX_COCONUTS_SHOWN)


## The look a palm on `cell` of layout `layout_id` draws, of `count` looks (art-prop-polish D4): its
## cell's hash, so every peer draws the same look, and no random number generator is called.
## Today's palm (0) when there is one look or none.
static func palm_look(layout_id: StringName, cell: Vector2i, count: int) -> int:
	if count <= 1:
		return 0
	return (TerrainArt.cell_hash(layout_id, cell) >> PALM_LOOK_SHIFT) % count


## The nest is layout data, the same on every peer.
static func shows_nest(palm_index: int, nest_palms: Array[int]) -> bool:
	return nest_palms.has(palm_index)


static func fire_frame(lit: bool) -> StringName:
	return FIRE_LIT if lit else FIRE_OUT


static func catcher_frame(cups: int) -> StringName:
	return CATCHER_WATER if cups > 0 else CATCHER_EMPTY


## The cajón with `used` of its `slots` holding something: shut while empty, the lid lifted on what
## is in it, thrown back once every slot is used (a locker with no slots stays shut).
static func locker_frame(used: int, slots: int) -> StringName:
	if used <= 0 or slots <= 0:
		return LOCKER_EMPTY
	return LOCKER_FULL if used >= slots else LOCKER_STOCKED


## The fogón burns as a fire does: lit, or cold with a wisp of smoke.
static func stove_frame(lit: bool) -> StringName:
	return FIRE_LIT if lit else FIRE_OUT


## A site's stage from its item and tag deposits and its progress. An entry holding 0 is no
## deposit (design.md T10). There is no built stage: the structure replaces the site.
static func site_stage(deposited: Dictionary, tags_deposited: Dictionary, progress: float) -> StringName:
	if progress >= SITE_HALF_PROGRESS:
		return SITE_HALF_BUILT
	if _any_above_zero(deposited) or _any_above_zero(tags_deposited):
		return SITE_MATERIALS
	return SITE_MARKED


## A bench-placed site can stay in the tree, built, until the spawner removes it.
static func site_marker_shown(built: bool) -> bool:
	return not built


## Whole above 66, worn above 33, breaking above 0; nothing at 0, where the deck has sunk.
static func raft_frame(integrity: float) -> StringName:
	if integrity > RAFT_WORN_MAX:
		return RAFT_WHOLE
	if integrity > RAFT_BREAKING_MAX:
		return RAFT_WORN
	if integrity > 0.0:
		return RAFT_BREAKING
	return NO_FRAME


## The frame of a crossing vessel at `value` of its route's `nominal` integrity (vessel-car-board
## D4): the raft's thresholds as shares, whole above two thirds and worn above one third. A raft
## (nominal 100) draws as raft_frame does; a car at 95 of 160 is worn, a new board at 60 of 60
## whole. Nothing without a nominal.
static func vessel_frame(value: float, nominal: float) -> StringName:
	if nominal <= 0.0:
		return NO_FRAME
	return raft_frame(value / nominal * 100.0)


## art-terrain-polish D3 (C14): which way a raft or its site leans toward land from its origin's cell
## `cell`: -1 (west) when only the west neighbour is land, 1 (east) when only the east one is, 0 when
## neither. la-balsa-de-verdad: with land on both sides, toward the better bed for the raft (`_bed`: sand
## first, then rock, then bushes), west on a tie. It reads the session's terrain, the same on every peer.
static func land_side(terrain: TerrainQuery, cell: Vector2i) -> int:
	var west: bool = not TerrainQuery.is_water(terrain.terrain_at(cell + Vector2i.LEFT))
	var east: bool = not TerrainQuery.is_water(terrain.terrain_at(cell + Vector2i.RIGHT))
	if west and east:
		return 1 if _bed(terrain, cell, 1) > _bed(terrain, cell, -1) else -1
	return -1 if west else 1 if east else 0


# How good a bed the ground on `side` of `cell` is for the raft's picture where it would lie (`land_drop`).
# One it would hang half off counts only its land; on any other what tells is how much is sand, then how much
# is free of bushes.
static func _bed(terrain: TerrainQuery, cell: Vector2i, side: int) -> int:
	var under: Array[Vector2i] = raft_cells(cell, side, int(land_drop(terrain, cell, side)) / IslandLayout.TILE)
	var land: int = 0
	var sand: int = 0
	var open: int = 0
	for at: Vector2i in under:
		var ground: DataEnums.Terrain = terrain.terrain_at(at)
		if not TerrainQuery.is_water(ground):
			land += 1
			sand += int(SANDS.has(ground))
			open += int(not BUSHES.has(ground))
	return land if land * 2 < under.size() else 1000 + sand * 20 + open


## The cells the raft's picture covers from its site at `cell`, leaning to `side` (`land_side`) and lying
## `drop` rows south of it.
static func raft_cells(cell: Vector2i, side: int, drop: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for along: int in RAFT_COLUMNS:
		for up: int in RAFT_ROWS:
			cells.append(cell + Vector2i(along * side if side != 0 else along - RAFT_COLUMNS / 2, drop - up))
	return cells


## la-balsa-de-verdad: how many pixels south of its site the raft, its site and its fittings are drawn. The
## picture is six tiles long and three deep, standing on the site's row: on a shore that looks north it would
## lie out on the water. There it lies the fewest rows south, up to DROP_ROWS, that put the most of it on
## land; where two thirds of it are on land already it stays. Drawing only: `side` is `land_side`'s.
static func land_drop(terrain: TerrainQuery, cell: Vector2i, side: int) -> float:
	var best: int = 0
	var most: int = 0
	for drop: int in DROP_ROWS + 1:
		var land: int = 0
		for under: Vector2i in raft_cells(cell, side, drop):
			land += int(not TerrainQuery.is_water(terrain.terrain_at(under)))
		if drop == 0 and land * 3 >= RAFT_COLUMNS * RAFT_ROWS * 2:
			return 0.0
		if land > most:
			best = drop
			most = land
	return float(best * IslandLayout.TILE)


## The offset of an uncentred sprite whose frame stands bottom-centre on its node's origin.
static func frame_offset(frame_size: Vector2) -> Vector2:
	return Vector2(-floorf(frame_size.x / 2.0), -frame_size.y)


## The rect a frame covers when it stands bottom-centre on `foot`.
static func foot_rect(foot: Vector2, frame_size: Vector2) -> Rect2:
	return Rect2(foot + frame_offset(frame_size), frame_size)


## The kind a structure node is drawn as; empty for one that draws nothing (a drink spot). A build
## site is a stake marker unless StructureArtData has stages for its recipe.
static func kind_of(node: Node) -> StringName:
	if node is Palm:
		return KIND_PALM
	if node is Workbench:
		return KIND_WORKBENCH
	if node is Fire:
		return KIND_FIRE
	if node is RainCatcher:
		return KIND_RAIN_CATCHER
	if node is BuildSite:
		return KIND_STAKE
	if node is Raft:
		return KIND_RAFT
	if node is IslandSign:
		return KIND_SIGN
	if node is RaftLocker:
		return KIND_LOCKER
	if node is RaftStove:
		return KIND_STOVE
	return NO_FRAME


static func _any_above_zero(amounts: Dictionary) -> bool:
	for key: Variant in amounts:
		var amount: Variant = amounts[key]
		if amount is int and int(amount) > 0:
			return true
	return false
