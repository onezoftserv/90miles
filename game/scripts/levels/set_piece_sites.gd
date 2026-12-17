class_name SetPieceSites
extends RefCounted
## la-balsa-en-la-sala (island-generation "Set pieces on a drawn island"): which set pieces a drawn
## island stands, and where. A hand-drawn layout names each set piece it may hold by id with its cell
## (`IslandLayoutData.set_piece_cells`); a piece stands when its roll holds: never at run seed 0 (the
## island as drawn), never before its `min_island`, else one draw against its `chance` from dice of
## its own (the run seed, the island's number in the journey and the piece's id), so every peer
## stands the same pieces with no message and no other roll of the island moves. A choice taken
## leaves the run flag `set_piece:<piece>:<choice>`: a piece that stands once a run stands closed on a
## later visit.

const SET_PIECES: StringName = &"set_pieces"
const SITE_SCENE: PackedScene = preload("res://scenes/structures/set_piece_site.tscn")
## The run flag a taken choice leaves, by piece id and choice id.
const FLAG_FORMAT: String = "set_piece:%s:%s"

# Tests: piece id -> stands or not, whatever the dice. `_held_off` keeps every piece no pin names
# off (the GUT hook, so a suite that lands on the village meets its houses as drawn).
static var _pins: Dictionary[StringName, bool] = {}
static var _held_off: bool = false


## Whether `piece` stands on the island `journey_index` of the run `run_seed`.
static func rolled(piece: SetPieceData, run_seed: int, journey_index: int) -> bool:
	if piece == null:
		return false
	if _pins.has(piece.id):
		return _pins[piece.id]
	if _held_off or run_seed == 0 or journey_index < piece.min_island:
		return false
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, journey_index, String(piece.id)])
	return dice.randf() < piece.chance


## el-dron (content-data "A set piece's place filters"): whether `piece` may stand on an island of
## `chain`: the chain's family among the piece's families or its id among its ids (both lists empty: any
## chain), and the chain's band among its bands (empty: any band), as the creature spawn rules read
## theirs. No chain (a drawn island) fits only a piece with no filter.
static func fits(piece: SetPieceData, chain: ChainData) -> bool:
	if piece == null:
		return false
	if chain == null:
		return piece.chain_families.is_empty() and piece.chain_ids.is_empty() and piece.distance_bands.is_empty()
	var placed: bool = (piece.chain_families.is_empty() and piece.chain_ids.is_empty()) \
		or piece.chain_families.has(chain.family) or piece.chain_ids.has(chain.id)
	return placed and (piece.distance_bands.is_empty() or piece.distance_bands.has(chain.distance_band))


## la-humareda (content-data "A set piece's place filters"): whether `piece`, read by the island's own
## family instead of its chain, may stand on an island of `family` (a layout's `chain_family`, which a
## drawn island has too): the family among the piece's families (an empty list, any family). Its chain
## ids and bands are not read.
static func fits_family(piece: SetPieceData, family: DataEnums.ChainFamily) -> bool:
	if piece == null:
		return false
	return piece.chain_families.is_empty() or piece.chain_families.has(family)


## Tests: `id` stands (`stands` true) or not, whatever the dice, until `unpin_all` or `hold_off`.
static func pin(id: StringName, stands: bool) -> void:
	_pins[id] = stands


## Tests: the dice decide again.
static func unpin_all() -> void:
	_pins.clear()
	_held_off = false


## The GUT hook: no piece stands unless a test pins it.
static func hold_off() -> void:
	_pins.clear()
	_held_off = true


## el-entierro: whether a piece that stands with no dice (the funeral, once a companion is dead) may
## stand: a pin decides it, the GUT hook keeps it off, and otherwise it does.
static func allows(id: StringName) -> bool:
	if _pins.has(id):
		return _pins[id]
	return not _held_off


## The set pieces `layout` names that stand for `run_seed` at island `journey_index`: piece id -> cell,
## in id order. A cell naming no set piece stands nothing (the content check reports it).
static func standing(layout: IslandLayoutData, run_seed: int, journey_index: int, catalog: ContentCatalog = null) -> Dictionary[StringName, Vector2i]:
	var out: Dictionary[StringName, Vector2i] = {}
	if layout == null or layout.set_piece_cells.is_empty():
		return out
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var ids: Array[StringName] = []
	for id: StringName in layout.set_piece_cells:
		ids.append(id)
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		var piece := content.get_entry(SET_PIECES, id) as SetPieceData
		if rolled(piece, run_seed, journey_index):
			out[id] = layout.set_piece_cells[id]
	return out


## The run flag choice `choice_id` of piece `piece_id` leaves.
static func flag_of(piece_id: StringName, choice_id: StringName) -> StringName:
	return StringName(FLAG_FORMAT % [piece_id, choice_id])


## The choice of `piece` taken earlier in the run `record` keeps, or empty: only for a piece that
## stands once a run.
static func taken(record: RunRecord, piece: SetPieceData) -> StringName:
	if record == null or piece == null or not piece.once_per_run:
		return &""
	for choice: ChoiceData in piece.choices:
		if choice != null and record.has_flag(flag_of(piece.id, choice.id)):
			return choice.id
	return &""


## Every peer: the sites of the set pieces `island` stands, in `session`, each on its cell over the
## building drawn there (null for open ground). Returns them.
static func furnish(session: CoopSession, island: SandbarIsland) -> Array[SetPieceSite]:
	var sites: Array[SetPieceSite] = []
	if session == null or island == null or island.layout == null:
		return sites
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var cells: Dictionary[StringName, Vector2i] = standing(island.layout, seed_value if seed_value is int else 0, island.journey_index)
	for id: StringName in cells:
		var piece := GameState.content.get_entry(SET_PIECES, id) as SetPieceData
		var site := SITE_SCENE.instantiate() as SetPieceSite
		site.setup(piece, cells[id], island.shelter_at(cells[id]))
		session.add_child(site)
		site.close_if_taken(session.run_record)
		sites.append(site)
	return sites
