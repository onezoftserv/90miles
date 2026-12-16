class_name NeveraDeriva
extends Node
## la-nevera-a-la-deriva (island-generation "The floating cooler"; coop-networking "The floating cooler
## on every peer"): set piece 1, a sealed cooler afloat 6 tiles out with two reef sharks round it. The
## island furnishes it when the piece fits the island's chain (SetPieceSites.fits: the mid and far
## bands), its roll holds for the island (SetPieceSites.rolled) and the run has not taken it yet
## (SetPieceSites.taken): a session child at the same path on every peer, gone with the island's
## other furniture.
## - Every peer: the cooler's cell, read from the built island on the piece's own dice (a deep cell
##   `offshore_distance_tiles` from the nearest land, else the first of one further, one nearer, two
##   further), so no message is needed; its look (NeveraDerivaView) and its grab point
##   (NeveraDerivaGrab); this peer's player reads the first-sight line once in the stay, coming within
##   SEEN_TILES of it while it floats.
## - Host: the piece's sharks (its `spawns`), spawned through the island's creature spawner after its
##   own creatures, on deep cells round the cooler on the piece's own dice, each posted at the cooler
##   with a home range of its own (Creature.home_range_tiles).
## - Host: a grab held to its end by a player who may grab it hands them the closed cooler, sealed
##   with the piece's `contents`, and sets the run flag of the piece's choice; refused (no slot, too
##   heavy), the holder reads the choice's refusal and it keeps floating.
## - Every peer: the run flag reaches it as every run flag does, and the cooler leaves the water when
##   it is set (a joiner's flags too).
## It lays nothing on the island and moves nothing of the island's. Solo: the peer is the host and
## nothing is sent.

const NAME: StringName = &"NeveraDeriva"
const GRAB_NAME: StringName = &"Agarrar"
const PIECE_ID: StringName = &"floating_cooler"
const CHOICE_ID: StringName = &"agarrar"
const SET_PIECES: StringName = &"set_pieces"
const CREATURES: StringName = &"creatures"
const HOST_ID: int = CoopSession.HOST_ID
const NO_CELL: Vector2i = Vector2i(-1, -1)
const TILE: float = 16.0
## The closed cooler the grab hands over (crafting-inventory "The cooler").
const BUNDLE_ITEM: StringName = &"nevera_cerrada"
## HUD line (HudText.lines) read at the first sight.
const SEEN_LINE: StringName = &"nevera_deriva_seen"
## What `said` records for a refusal read on this peer.
const REFUSED: StringName = &"refused"
## Mixed into the piece's dice: one for its cell, one for its sharks, one for its contents.
const CELL_SALT: String = "cell"
const SHARK_SALT: String = "sharks"
const CONTENTS_SALT: String = "contents"
## Distances tried after the piece's own when no deep cell lies at it: one further, one nearer, two
## further (7, 5 and 8 round 6).
const FALLBACK_STEPS: Array[int] = [1, -1, 2]
## The sharks are laid on deep cells this many tiles (Chebyshev) from the cooler, at least
## SHARK_LAND_TILES from land.
const SHARK_NEAR_TILES: int = 2
const SHARK_FAR_TILES: int = 3
const SHARK_LAND_TILES: int = 3
## Their home range of their own, in tiles round the cooler.
const SHARK_RANGE_TILES: float = 4.0
## A swimmer this near the cooler may grab it.
const REACH_TILES: float = 1.5
## The grab's hold.
const HOLD_S: float = 1.0
## A player this near the floating cooler reads the first-sight line.
const SEEN_TILES: float = 10.0

var piece: SetPieceData = null
var choice: ChoiceData = null
var words: HudText = HudText.load_default()
## Which island of the journey this is (1-based) and the run's seed: they seed the dice.
var journey_index: int = 0
var run_seed: int = 0
var cell: Vector2i = NO_CELL
## The cooler still floats on this peer.
var afloat: bool = true
## This peer's player has read the first-sight line this stay.
var seen_said: bool = false
## Host: the sharks it spawned.
var sharks: Array[Creature] = []
## Host: grabs taken and refused (tests).
var grabs: int = 0
var refusals: int = 0
## The lines read on this peer (tests).
var said: Array[StringName] = []
## Host: refusals sent to clients.
var sent_count: int = 0
var point: NeveraDerivaGrab = null
var view: NeveraDerivaView = null

var _session: CoopSession = null


## Every peer: the floating cooler of the island `index` (1-based) of `session`'s run, on the island
## `built` of `chain`, or null when its set piece does not fit the chain, its roll does not hold there
## (never at run seed 0), the run has already taken it, or the island has no cell for it. The host
## spawns its sharks through `spawner` (none without one) once the spawner has begun.
static func furnish(session: CoopSession, built: IslandLayout, index: int, chain: ChainData, spawner: CreatureSpawner = null) -> NeveraDeriva:
	if session == null or built == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var of_seed: int = seed_value if seed_value is int else 0
	var of_piece: SetPieceData = piece_of()
	if not stands(of_piece, chain, of_seed, index):
		return null
	if not SetPieceSites.taken(session.run_record, of_piece).is_empty():
		return null
	var at: Vector2i = cell_for(of_piece, built, of_seed, index)
	if at == NO_CELL:
		return null
	var keeper := NeveraDeriva.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, at, index, of_seed)
	if spawner != null:
		# After the spawner's own start (deferred too), when it is known whether this peer is the host.
		keeper.spawn_sharks.call_deferred(spawner, built)
	return keeper


## The floating cooler's set piece, or null.
static func piece_of(catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null or not content.has_entry(SET_PIECES, PIECE_ID):
		return null
	return content.get_entry(SET_PIECES, PIECE_ID) as SetPieceData


## The piece's choice `id`, or null.
static func choice_of(of_piece: SetPieceData, id: StringName) -> ChoiceData:
	if of_piece == null:
		return null
	for each: ChoiceData in of_piece.choices:
		if each != null and each.id == id:
			return each
	return null


## Whether the cooler floats on the island `index` of the run `of_seed`, of `chain`.
static func stands(of_piece: SetPieceData, chain: ChainData, of_seed: int, index: int) -> bool:
	return SetPieceSites.fits(of_piece, chain) and SetPieceSites.rolled(of_piece, of_seed, index)


## The run flag a taken cooler leaves.
static func flag() -> StringName:
	return SetPieceSites.flag_of(PIECE_ID, CHOICE_ID)


## The floating cooler of `session`'s island, or null.
static func of(session: CoopSession) -> NeveraDeriva:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as NeveraDeriva


## The cooler's cell on `built` for the run `of_seed` at island `index`: a deep cell whose Chebyshev
## distance to the nearest land (PoiPlacer.LAND_TERRAIN) is the piece's `offshore_distance_tiles`,
## chosen on the piece's own dice among every such cell in index order; with none, the same at one
## tile further, one nearer, then two further; NO_CELL with none of those. Read from the island as
## built (a tide never turns deep water), the same on every peer.
static func cell_for(of_piece: SetPieceData, built: IslandLayout, of_seed: int, index: int) -> Vector2i:
	if of_piece == null or built == null or built.size.x <= 0 or built.size.y <= 0:
		return NO_CELL
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var deep: PackedInt32Array = _deep_mask(grid, built)
	var to_land: PackedInt32Array = _to_land(grid, built)
	var out: int = maxi(of_piece.offshore_distance_tiles, 1)
	var tries: Array[int] = [out]
	for step: int in FALLBACK_STEPS:
		tries.append(out + step)
	for distance: int in tries:
		if distance <= 0:
			continue
		var cells := PackedInt32Array()
		for i: int in grid.cell_count():
			if deep[i] == 1 and to_land[i] == distance:
				cells.append(i)
		if cells.is_empty():
			continue
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([of_seed, index, String(of_piece.id), CELL_SALT])
		return grid.cell_of(cells[dice.randi_range(0, cells.size() - 1)])
	return NO_CELL


## The cells the piece's `count` sharks are laid on round `at`, on the piece's own dice: deep cells
## SHARK_NEAR_TILES to SHARK_FAR_TILES (Chebyshev) from it and at least SHARK_LAND_TILES from land,
## each once; fewer when fewer such cells exist.
static func shark_cells(of_piece: SetPieceData, built: IslandLayout, at: Vector2i, count: int, of_seed: int, index: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if of_piece == null or built == null or count <= 0:
		return out
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var deep: PackedInt32Array = _deep_mask(grid, built)
	var to_land: PackedInt32Array = _to_land(grid, built)
	var free: Array[Vector2i] = []
	for dy: int in range(-SHARK_FAR_TILES, SHARK_FAR_TILES + 1):
		for dx: int in range(-SHARK_FAR_TILES, SHARK_FAR_TILES + 1):
			var ring: int = maxi(absi(dx), absi(dy))
			var spot: Vector2i = at + Vector2i(dx, dy)
			if ring < SHARK_NEAR_TILES or not grid.has(spot):
				continue
			var i: int = grid.index_of(spot)
			if deep[i] == 1 and to_land[i] >= SHARK_LAND_TILES:
				free.append(spot)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([of_seed, index, String(of_piece.id), SHARK_SALT])
	while out.size() < count and not free.is_empty():
		out.append(free.pop_at(dice.randi_range(0, free.size() - 1)))
	return out


static func _deep_mask(grid: IslandGrid, built: IslandLayout) -> PackedInt32Array:
	var deep := grid.filled(0)
	for i: int in grid.cell_count():
		if built.terrain.terrain_at(grid.cell_of(i)) == DataEnums.Terrain.DEEP:
			deep[i] = 1
	return deep


static func _to_land(grid: IslandGrid, built: IslandLayout) -> PackedInt32Array:
	var land := grid.filled(0)
	for i: int in grid.cell_count():
		if PoiPlacer.LAND_TERRAIN.has(built.terrain.terrain_at(grid.cell_of(i))):
			land[i] = 1
	return grid.chebyshev_from(land)


## Every peer: follows the cooler of island `index` in `session` (null in unit tests: then it is the
## host and sends nothing), floating on `at_cell`; `of_seed` seeds its dice.
func setup(session: CoopSession, at_cell: Vector2i, index: int = 0, of_seed: int = 0) -> void:
	_session = session
	journey_index = index
	run_seed = of_seed
	piece = piece_of() if piece == null else piece
	choice = choice_of(piece, CHOICE_ID)
	cell = at_cell
	if point == null:
		point = NeveraDerivaGrab.new()
		point.name = GRAB_NAME
		point.setup(self, HOLD_S)
		point.position = IslandLayout.cell_center(cell)
		point.interacted.connect(_on_grabbed)
		add_child(point)
	if view == null:
		view = NeveraDerivaView.new()
		add_child(view)
		view.bind(self)


func _physics_process(delta: float) -> void:
	step(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Where the cooler floats, in the session's coordinates.
func spot() -> Vector2:
	return IslandLayout.cell_center(cell)


## `delta` seconds: the cooler leaves the water once its flag is set (the host's take, a client's
## flag, a joiner's); this peer's player reads the first-sight line once, coming within sight of it.
func step(_delta: float) -> void:
	if afloat and _session != null and _session.run_record != null and _session.run_record.has_flag(flag()):
		take_off()
	if not afloat or seen_said:
		return
	var own: PlayerBody = _own_body()
	if own != null and DroneKeeper.on_the_island(own) and own.position.distance_to(spot()) <= SEEN_TILES * TILE:
		seen_said = true
		_say(SEEN_LINE)


## Host: the piece's sharks, through `spawner`, on their cells round the cooler (shark_cells, every
## creature row's count together, laid in row order), each posted at the cooler with SHARK_RANGE_TILES
## of its own. None on a client, without a spawner or once spawned.
func spawn_sharks(spawner: CreatureSpawner, built: IslandLayout) -> Array[Creature]:
	if not sharks.is_empty() or piece == null or not is_instance_valid(spawner) or not is_host():
		return sharks
	if _session != null and not is_inside_tree():
		return sharks
	var catalog: ContentCatalog = GameState.content
	var kinds: Array[CreatureData] = []
	var row_index: int = 0
	for row: SpawnEntryData in piece.spawns:
		row_index += 1
		if row == null or row.kind != SpawnEntryData.Kind.CREATURE or not catalog.has_entry(CREATURES, row.ref_id):
			continue
		var data := catalog.get_entry(CREATURES, row.ref_id) as CreatureData
		for i: int in _rolled(row, row_index, SHARK_SALT):
			kinds.append(data)
	var cells: Array[Vector2i] = shark_cells(piece, built, cell, kinds.size(), run_seed, journey_index)
	for i: int in cells.size():
		var made: Creature = spawner.spawn_at(kinds[i], IslandLayout.cell_center(cells[i]))
		if made == null:
			continue
		made.nest = spot()
		made.home_range_tiles = SHARK_RANGE_TILES
		sharks.append(made)
	return sharks


## Whether `body` may grab the cooler now: it still floats, and `body` can act (alive, on their feet,
## not gone), is nobody's captive, is swimming (or diving) and is within REACH_TILES of it.
func can_grab(body: PlayerBody) -> bool:
	if not afloat or body == null or not is_instance_valid(body) or not NpcRole.can_act(body) or body.captive:
		return false
	if body.movement_state != MovementStep.Move.SWIM and body.movement_state != MovementStep.Move.DIVE:
		return false
	return body.position.distance_to(spot()) <= REACH_TILES * TILE


## The stacks the cooler holds, read from `inventory`'s items: each ITEM row of the piece's contents
## in data order, its count rolled on the piece's own dice (its rows hold one count each), fresh.
func contents_for(inventory: Inventory) -> Array[InventorySlot]:
	var stacks: Array[InventorySlot] = []
	if piece == null or inventory == null:
		return stacks
	var row_index: int = 0
	for row: SpawnEntryData in piece.contents:
		row_index += 1
		if row == null or row.kind != SpawnEntryData.Kind.ITEM:
			continue
		var item: ItemData = inventory.item_for(row.ref_id)
		var count: int = _rolled(row, row_index, CONTENTS_SALT)
		if item == null or count <= 0:
			continue
		var stack := InventorySlot.new()
		stack.item_id = row.ref_id
		stack.count = count
		stack.uses_left = item.durability
		stack.spoil_left_s = item.spoil_s if item.spoil_s > 0.0 else 0.0
		stacks.append(stack)
	return stacks


## Host: `body`'s grab was held to its end. Taken when they may still grab it and the closed cooler
## with its contents goes into their inventory: the run flag, and the cooler leaves the water; refused,
## the holder reads the choice's refusal and it keeps floating.
func grabbed(body: PlayerBody) -> void:
	if not is_host() or not can_grab(body):
		return
	var stacks: Array[InventorySlot] = contents_for(body.inventory)
	if stacks.is_empty() or not body.inventory.add_bundle(BUNDLE_ITEM, stacks):
		refusals += 1
		_refuse(body)
		return
	grabs += 1
	if _session != null and _session.run_record != null:
		_session.run_record.set_flag(flag())
	take_off()


## Every peer: the cooler is gone from the water; nothing offers its grab any more.
func take_off() -> void:
	if not afloat:
		return
	afloat = false
	if point != null:
		point.enabled = false
	if view != null:
		view.visible = false


## Clients: the host refused this peer's grab (no slot, or too heavy).
@rpc("authority", "call_remote", "reliable")
func receive_refused() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	_say_refusal()


func _on_grabbed(by: Node) -> void:
	var body := by as PlayerBody
	if body != null:
		grabbed(body)


# Host: the refusal reaches the player who held: read here for the host's own player (offline too),
# sent to a client's.
func _refuse(body: PlayerBody) -> void:
	var peer: int = _session.peer_of(body) if _session != null and is_inside_tree() else HOST_ID
	if peer == HOST_ID or peer <= 0:
		_say_refusal()
		return
	if multiplayer.get_peers().has(peer):
		receive_refused.rpc_id(peer)
		sent_count += 1


func _say_refusal() -> void:
	said.append(REFUSED)
	if choice != null and _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, choice.refusal_es, choice.refusal_en)


# This peer's player reads `key`.
func _say(key: StringName) -> void:
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))


# This peer's own player, or null (no session, out of the tree).
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	return _session.body(_session.multiplayer.get_unique_id())


# A row's count on the piece's own dice: its low end when it holds one count.
func _rolled(row: SpawnEntryData, row_index: int, salt: String) -> int:
	if row.count.y <= row.count.x:
		return maxi(row.count.x, 0)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, journey_index, String(PIECE_ID), salt, row_index])
	return dice.randi_range(row.count.x, row.count.y)
