class_name SandbarIsland
extends Node2D
## A handmade island (island-generation "Handmade sandbar", "Handmade coast cay" and "Any handmade
## layout builds the island"), built from the layout it is given: the grid, the palms, the
## workbench, the lagoon, the signs and the pick-ups. Its `Terrain` child (TerrainView) draws the
## ground from the grid on every peer and only reads it, and its `Decor` child (DecorView) the
## layout's scenery cells over it. The layout is set before the island enters
## the tree (the sandbar is the default). Terrain, palms, workbench, drinking spots and signs are
## built on every peer from the same data; the pick-ups are placed and refreshed by the host alone,
## through the session's pick-up spawner. The class keeps its name from the first island. The
## shelter `shelter_art.tres` names for the layout (the sandbar's lean-to) stands over the hut on
## every peer, drawing only.

const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const SHELTER_NAME: StringName = &"Shelter"
const BENCH_NAME: StringName = &"HutWorkbench"
const ROUTES_NAME: StringName = &"Routes"
const CREATURES_NAME: StringName = &"Creatures"
## la-balsa-de-los-que-quedan: the HudText line of a player whose party's raft left without them.
const LEFT_BEHIND: StringName = &"left_behind"
const LEFT_BEHIND_MORE: StringName = &"left_behind_more"
const RAFT_SITE_NAME: StringName = &"RaftSite"
const RAFT_NAME: StringName = &"Raft"
const RAFT_RECIPE_ID: StringName = &"raft"
const SQUALL_ID: StringName = &"squall"
const DRINK_SPOT_NAME: String = "DrinkSpot%d"
const CHEST_SCENE: PackedScene = preload("res://scenes/structures/chest.tscn")
const SIGN_NAME: String = "Sign%d"
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const PALM_SYNC_NAME: StringName = &"PalmSync"
## Host: how often the island checks whether the party has changed (la-travesia "Per head").
const PARTY_CHECK_S: float = 1.0
## tuning-pass-1: the harvest holds (CraftingTuning.harvest_hold_s).
const HARVEST_TUNING: CraftingTuning = preload("res://resources/crafting_tuning.tres")

## The island to build. Setting it renews the terrain, bounds and lists below, so set it before
## the island enters the tree.
@export var layout: IslandLayoutData = preload("res://resources/islands/sandbar.tres"):
	set(value):
		layout = value
		_built = null
		_terrain = null

## Off only in tests that count pick-ups or inventories; the run keeps its crabs, gulls and shark.
var with_creatures: bool = true
## The island's number in the run (1-based, IslandHistory's): its Journey.stage thins what it holds
## and adds to its creatures (la-travesia "The ramp"). The island keeper sets it before the island
## enters the tree; the first island keeps 1.
var journey_index: int = 1
## The layout as read (IslandLayout), on the first ask for it, so an island given its layout never reads
## the default one too, and one whose preparation read it takes that reading (el-desembarco-ligero).
var built: IslandLayout:
	get:
		if _built == null:
			_built = IslandSource.take_built(layout)
		return _built
## The ground the players read: the built terrain, then the tide's (furnish).
var terrain: GridTerrain:
	get:
		return _terrain if _terrain != null else built.terrain
	set(value):
		_terrain = value
## The game's one sky's climate (weather-daynight); the session and the bodies read it.
var climate: ClimateState = WeatherManager.sky.climate
## The island in pixels: the run camera stays inside it.
var bounds: Rect2i:
	get:
		return Rect2i(Vector2i.ZERO, built.size * IslandLayout.TILE)
## The palms in layout order, the same on every peer.
var palms: Array[Palm] = []

var _built: IslandLayout = null
var _terrain: GridTerrain = null
var _session: CoopSession
var _weather_id: StringName = &""
## Host: each placed pick-up's spec and its node (null, or freed, once taken).
var _placed: Array[Dictionary] = []
## Host: the units laid so far for each of the layout's pick-ups, and the coconuts given to each
## palm, for the largest party the island has seen (la-travesia "Per head": a late joiner brings
## their share; nothing is taken back when someone dies).
var _laid: Array[int] = []
var _palm_given: Array[int] = []
var _food_laid: bool = false
var _party_laid: int = 0
## de-a-dos: this island may still deal who looks for what: not once somebody
## stood on it (whoever comes later takes the next place).
var _errands_open: bool = true
var _party_clock: Timer = null
var _first_laying: bool = true
## lo-que-iba-en-la-balsa, host: on a pick-up of what a smashed raft left, while nobody has had it.
const LEFTOVER_META: StringName = &"smash_leftover"
## lo-que-el-ciclon-se-lleva: the mark of a placed pick-up that the storm under way has laid again already.
const BY_STORM: StringName = &"by_storm"

## el-ciclon, host: rafts the hurricane smashed on this island.
var smashed_count: int = 0


func _ready() -> void:
	# Y-sorted like the island root and the World above it, so each palm sorts by its trunk base
	# with the players, creatures and pick-ups (art-pass "Draw order by foot position").
	var grove := Node2D.new()
	grove.name = "Palms"
	grove.y_sort_enabled = true
	add_child(grove)
	for i: int in built.palms.size():
		var palm := PALM_SCENE.instantiate() as Palm
		palm.position = IslandLayout.cell_center(built.palms[i])
		palm.coconuts = built.palm_coconuts[i]
		palm.climb_effects = layout.climb_effects
		palm.hold_s = layout.climb_hold_s
		grove.add_child(palm)
		palms.append(palm)
	_place_shelter()


# The layout's shelter, if the art data names one, with its origin on the hut's back edge (the top
# edge of the hut's northmost row), centred on the hut, so it sorts with the palms and the session.
func _place_shelter() -> void:
	# el-faro: by the layout's id, else its chain's (the lighthouse's keeper's house).
	var scene: PackedScene = ShelterArtData.standard().shelter_of(layout)
	var cells: Array[Vector2i] = shelter_block(built)
	if ShelterArtData.standard().caves.get(IslandSource.source_id(layout), false):
		cells = TideBand.cave_roof(built)
	if scene == null or cells.is_empty():
		return
	# el-caserio (island-generation "A building over each roof"): one building over each block of
	# roofed cells (the fishing village's three houses), centred on its block with its origin on the
	# block's back edge; the first keeps the name every island's one building has always had.
	var blocks: Array[Array] = roof_blocks(cells)
	for k: int in blocks.size():
		var block: Array = blocks[k]
		var first: Vector2i = block[0]
		var west: int = first.x
		var east: int = west
		var back: int = first.y
		for cell: Vector2i in block:
			west = mini(west, cell.x)
			east = maxi(east, cell.x)
			back = mini(back, cell.y)
		var shelter := scene.instantiate() as Node2D
		shelter.name = SHELTER_NAME if k == 0 else StringName("%s%d" % [SHELTER_NAME, k + 1])
		shelter.position = Vector2((west + east + 1) * IslandLayout.TILE / 2.0, back * IslandLayout.TILE)
		# las-cosas-del-caserio: a street of houses is not one house three times.
		if shelter is VillageHouse:
			(shelter as VillageHouse).take_place(k)
		add_child(shelter)
		SeeThrough.over(shelter)


## la-balsa-en-la-sala: the building drawn over the block of roofed cells that holds `cell` (the
## village's middle house is `Shelter2`), or null for open ground or a layout with no building.
func shelter_at(cell: Vector2i) -> Node2D:
	var blocks: Array[Array] = roof_blocks(shelter_block(built))
	for k: int in blocks.size():
		if blocks[k].has(cell):
			return get_node_or_null(NodePath(SHELTER_NAME if k == 0 else "%s%d" % [SHELTER_NAME, k + 1])) as Node2D
	return null


## el-caserio: `cells` split into blocks of cells joined side to side or corner to corner, each block's
## cells and the blocks themselves in reading order (the first cell of each block decides its place).
static func roof_blocks(cells: Array[Vector2i]) -> Array[Array]:
	var left: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		left[cell] = true
	var ordered: Array[Vector2i] = cells.duplicate()
	ordered.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or a.y == b.y and a.x < b.x)
	var blocks: Array[Array] = []
	for start: Vector2i in ordered:
		if not left.has(start):
			continue
		left.erase(start)
		var block: Array[Vector2i] = [start]
		var next: int = 0
		while next < block.size():
			var at: Vector2i = block[next]
			next += 1
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					var near: Vector2i = at + Vector2i(dx, dy)
					if left.has(near):
						left.erase(near)
						block.append(near)
		block.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or a.y == b.y and a.x < b.x)
		blocks.append(block)
	return blocks


## el-hotel: the roofed cells the island's shelter building is drawn over: the shade block of its
## standing POI that has one (the family's house, the hotel's shell, the keeper's house), so the
## shade of a beached car or a rental shack elsewhere on the island does not move it; else every
## shelter cell, as on a handmade island.
static func shelter_block(island: IslandLayout, catalog: ContentCatalog = null) -> Array[Vector2i]:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var ids: Array[String] = []
	for poi_id: StringName in island.poi_cells:
		ids.append(String(poi_id))
	ids.sort()
	for id: String in ids:
		var poi := content.get_entry(&"pois", StringName(id)) as PoiData if content != null else null
		if poi == null or poi.shade_tiles < 0:
			continue
		var anchor: Vector2i = island.poi_cells[StringName(id)]
		var block: Array[Vector2i] = []
		for cell: Vector2i in island.shelter_cells:
			if maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) <= poi.shade_tiles:
				block.append(cell)
		if not block.is_empty():
			return block
	return island.shelter_cells


func _exit_tree() -> void:
	if WeatherManager.weather_changed.is_connected(_on_weather_changed):
		WeatherManager.weather_changed.disconnect(_on_weather_changed)
	if WeatherManager.phase_changed.is_connected(_on_phase_changed):
		WeatherManager.phase_changed.disconnect(_on_phase_changed)


## Where players appear: the solo spawn point near the hut, or the co-op ones in join order.
func spawn_points(solo: bool) -> Array[Vector2]:
	var points: Array[Vector2] = []
	if solo:
		points.append(IslandLayout.cell_center(built.solo_spawn))
		return points
	for cell: Vector2i in built.coop_spawns:
		points.append(IslandLayout.cell_center(cell))
	return points


## Every peer: the workbench (when the layout has one), the routes, the raft's build site, the
## drinking spots, the signs, the palms' sync and the chest (when the layout has one, secret-cay)
## go in the session at the same path on each, and the island starts listening for squalls to end.
## The host also starts the creatures, unless the layout is off-graph.
func furnish(session: CoopSession) -> void:
	_session = session
	# el-cayo-real: the secret's hunt on every journey island, on every peer, so the host's word that
	# the map was taken reaches each copy (the host lays the island's piece in place_pickups).
	if not layout.off_graph and session.get_node_or_null(NodePath(SecretHunt.NAME)) == null:
		var hunt := SecretHunt.new()
		session.add_child(hunt)
		hunt.setup(session, self)
	if built.workbench.x >= 0:
		var bench := Workbench.new()
		bench.name = BENCH_NAME
		bench.position = IslandLayout.cell_center(built.workbench)
		_give_depth(bench, built.workbench)
		session.add_child(bench)
		# lo-que-el-ciclon-se-lleva: what its sites keep out from behind.
		built.terrain.covered = CoveredGround.of(built)
	_place_water_and_signs()
	# el-faro (island-generation "POI fittings"): the wells and lookouts of the standing POIs;
	# el-hoyo-azul: a hole's dives.
	# el-faro-apagado: those the island's chain variant lists stand broken (the dark lighthouse's well).
	# el-apagon: a generator (the resort's), its apagón rolled for this island of the run.
	PoiFittings.furnish(session, built, null, ChainVariants.broken_poi_ids(layout), journey_index, ChainVariants.variant_id(layout))
	_place_palm_sync()
	# cocos-al-viento: the keeper of the coconuts the squall's gusts shake down (it lays nothing here).
	CocoDrops.furnish(session, palms, built.palms, built.terrain, journey_index)
	# rest-and-sleep: the island's rest keeper, at the same path on every peer; the hut is its roof, and
	# bajo-techo: so is the ground where a building's picture shows them inside it.
	var rest := RestKeeper.new()
	rest.name = RestKeeper.NODE_NAME
	session.add_child(rest)
	rest.setup(session, built.hut_cells + built.terrain.indoors.keys())
	_place_chest()
	# tool-verbs (island-generation "Buried caches"): rolled after the island is built, by their keeper.
	BuriedCaches.furnish(session, built, layout, journey_index)
	# animo-auras, luto, la-cruz: the island's places of Ánimo and of mourning, by their keeper.
	AnimoPlaces.furnish(session, built, layout, journey_index)
	# mareas (weather-daynight "Tides"): the island's tide, by its keeper; the ground players read from here on.
	# las-noventa-millas: on the final bar (a chain submerged at high tide) the last tide instead.
	var tide: TideKeeper = TideKeeper.furnish(session, built, layout, journey_index, _chain_data())
	terrain = tide.live
	if tide.bar_floods:
		tide.bar_flooded.connect(_on_bar_flooded)
	# la-mar-llega-primero: what the sea takes as it comes in is seen going under.
	TideTakes.furnish(session, tide, get_node_or_null(^"Terrain") as TerrainView)
	# el-ciclon (weather-daynight "Hurricane boss"): a chain whose boss is a weather (the storm key's
	# hurricane) gets its keeper, which warns it on the host now; the tide takes its surge.
	var hurricane: HurricaneKeeper = HurricaneKeeper.furnish(session, _chain_data())
	if hurricane != null:
		tide.set_surge(hurricane)
		hurricane.came_in.connect(_on_hurricane_came_in)
		StormFinds.furnish(session, tide, get_node_or_null(^"Terrain") as TerrainView, _lay_storm_finds)
	# los-rayos (weather-daynight "Lightning comes with the storm key's storms"): a chain family that a
	# lightning weather lists (the storm key) gets its keeper, which strikes on the host.
	LightningKeeper.furnish(session, layout, built.size, journey_index, _chain_data())
	# el-dron (island-generation "The drone over the far islands"): on a far or final island, when the
	# drone's set piece rolls there (one stay in ten), its keeper, which flies it from the host.
	DroneKeeper.furnish(session, built.size, journey_index, _chain_data())
	# la-avioneta (island-generation "The patrol plane"): on a mid or far island, when the plane's set
	# piece rolls there, its keeper, which flies it from the host.
	AvionetaKeeper.furnish(session, built, journey_index, _chain_data())
	# el-concurso (island-generation "The radio contest at El Loco's cave"): on the rocky key, when the
	# contest's set piece rolls there (one stay in two), its keeper, which airs it from the host at night.
	ConcursoKeeper.furnish(session, built, journey_index, _chain_data())
	# la-candela-del-farallon (escape-routes "The cliff fire calls the fishing boat"): where the ground
	# has a beacon ground (the rocky key's cliff tops), the cliff fire's keeper: it tells a beacon on
	# every peer and counts the guard's notice on the host.
	CandelaKeeper.furnish(session, terrain)
	# la-trocha-y-el-alicate (player-movement "A trail cut through the mangrove"): where the ground has
	# mangrove, the machete's trail: cut on the host as players wade through with it, kept on every peer.
	TrochaKeeper.furnish(session, terrain)
	# el-casco-por-dentro (player-movement "Rotten deck plates"): where the ground has rotten plates (the
	# freighter's decks), their keeper: the host breaks them, every peer hears and sees them.
	var deck: DeckKeeper = DeckKeeper.furnish(session, terrain)
	var ship := get_node_or_null(NodePath(SHELTER_NAME)) as HullLook
	if ship != null:
		ship.deck = deck
		# la-sala-de-maquinas: what lies in her engine room is gone once her dives raise it.
		ship.dive = HoleDive.of(session)
	# el-manual: on one island of the run, the soaked manual's pages and stand, by their keeper.
	ManualPuzzle.furnish(session, built, layout, journey_index)
	var routes := IslandRoutes.new()
	routes.name = ROUTES_NAME
	session.add_child(routes)
	# la-esperanza: with the rows the run's own island rolled (Ramón's boat off the sandbar, 30%).
	routes.setup(session, IslandRoutes.offered_ids(layout), layout.get_meta(IslandLayoutWriter.CHAIN_META, &""), Journey.is_last(journey_index), layout.route_rows)
	routes.route_started.connect(_on_route_started)
	session.bag_taken.connect(_on_bag_taken)
	session.player_leaving.connect(_on_player_leaving)
	# dolphins, fishing-boat: the carriers seen off the beach, by the raft site (the solo spawn without
	# one); la-red-fantasma: a carrier whose starter POI the island holds (Vieja's ghost net) beside it.
	# cada-cosa-a-mano: the others clear of the ground the raft lies on.
	var raft_ground: Array[Vector2i] = []
	if built.raft_site.x >= 0:
		raft_ground = IslandLayout.raft_ground(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site))
	routes.place_sightings(built.terrain, built.size, built.raft_site if built.raft_site.x >= 0 else built.solo_spawn, built.route_starts, raft_ground)
	# el-nido: the carrier's nest in the sand near her, when the island's roll gives one.
	routes.place_nests(built, IslandRoutes.nest_seed(layout, journey_index), IslandRoutes.nest_avoid(built, layout, journey_index))
	_place_raft_site()
	# lo-pesao (island-generation "Heavy finds"): rolled after the island is built, by their keeper.
	HeavyLoads.furnish(session, built, layout, journey_index)
	# la-balsa-en-la-sala (island-generation "Set pieces on a drawn island"): the set pieces a drawn
	# island names that stand this run (the village's living-room raft), each over its house.
	SetPieceSites.furnish(session, self)
	# hay-gente: the lighthouse's lamp burns once the run's flags light it (drawing only).
	for tower: Node in find_children("*", "FaroTower", true, false):
		(tower as FaroTower).bind(session)
	# An off-graph layout (the secret cay) never gets creatures (island-generation "Any handmade
	# layout builds the island").
	var spawner: CreatureSpawner = null
	if with_creatures and not layout.off_graph:
		_place_creatures()
		spawner = session.get_node_or_null(NodePath(CREATURES_NAME)) as CreatureSpawner
	elif layout.off_graph and session.multiplayer.is_server() and session.sky != null and session.sky.set_norte(0):
		# el-ultimo-en-llegar: the spawner calms the sea of every other new island (el-norte).
		session.send_sky()
	# la-nevera-a-la-deriva (island-generation "The floating cooler"): on a mid or far island, when its
	# set piece rolls there (one stay in five, until the run takes it), the cooler afloat 6 tiles out.
	# After the creatures, so the host spawns its two sharks after the island's own (none without them).
	# Never off the graph (the secret cay).
	if not layout.off_graph:
		NeveraDeriva.furnish(session, built, journey_index, _chain_data(), spawner)
	# los-yates (island-generation "Three yachts of six"): on the yacht graveyard, the keeper of the six
	# sunk yachts, on every peer. After the creatures, so the host posts the island's El Tigre at them.
	SunkenVaults.furnish(session, built, spawner)
	# la-humareda (island-generation "Someone else's signal fire"): on an island whose patrol lands
	# squads, from island 2, when its set piece rolls there (one stay in five; lit once a run), its
	# keeper, which lights it on the far point from the host. After the creatures, so the host can
	# bring the patrol sooner. Never off the graph (the secret cay).
	if not layout.off_graph:
		Humareda.furnish(session, layout.chain_family, built.size, built.raft_site, journey_index)
	# la-chalupa (island-generation "The patrol dinghy"): on an island whose patrol lands squads, from
	# island 2, when its set piece rolls there (one stay in two; stolen once a run), its keeper, which
	# offers the squad's dinghy as a route when the squad leaves it alone. Never off the graph.
	if not layout.off_graph:
		Chalupa.furnish(session, layout.chain_family, journey_index)
	# el-chapuzon (island-generation "The patrol that stops"): on an island whose patrol lands squads,
	# from island 2, when its set piece rolls there (one stay in four; anchored once a run), its keeper,
	# which anchors the boat on a morning lap while its crew swims round it. Never off the graph.
	if not layout.off_graph:
		Chapuzon.furnish(session, built, layout.chain_family, journey_index)
	# el-domino (survival-meters "A night at the dominoes table"): the dominoes' game on every island, on
	# every peer, whatever island the box was carried to (its box is laid by the host in place_pickups).
	DominoNight.furnish(session)
	# el-entierro (island-generation "The funeral"): the graves of the companions who die, on every island
	# and every peer; the host lays a body lost at sea on the first shore it can lie on, and digs a grave
	# beside one that fell ashore.
	Entierro.furnish(session, built, journey_index, layout.off_graph)
	_weather_id = WeatherManager.weather_id()
	WeatherManager.weather_changed.connect(_on_weather_changed)
	WeatherManager.phase_changed.connect(_on_phase_changed)


# The chain this island was generated from (none for a handmade layout).
func _chain_data() -> ChainData:
	var id: StringName = layout.get_meta(IslandLayoutWriter.CHAIN_META, &"")
	if id.is_empty() or not GameState.content.has_entry(&"chains", id):
		return null
	return GameState.content.get_entry(&"chains", id) as ChainData


# las-noventa-millas (escape-routes "The tide takes the bar"), host: at the last tide's last step the
# raft leaves with everyone still on the island who can board.
func _on_bar_flooded(step: int, steps: int) -> void:
	if step < steps or not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return
	var routes := _session.get_node_or_null(NodePath(ROUTES_NAME)) as IslandRoutes
	if routes != null:
		routes.force_out()


# The lagoon's shore and the flavour signs, named by their order in the layout.
func _place_water_and_signs() -> void:
	for index: int in built.drink_spots.size():
		var spot := DrinkSpot.new()
		spot.name = DRINK_SPOT_NAME % index
		spot.position = IslandLayout.cell_center(built.drink_spots[index])
		spot.hold_time_s = layout.drink_hold_s
		spot.effects = layout.drink_effects
		_session.add_child(spot)
	for index: int in built.signs.size():
		var data := built.signs[index]["sign"] as IslandSignData
		var marker := IslandSign.new()
		marker.name = SIGN_NAME % index
		marker.position = IslandLayout.cell_center(built.signs[index]["cell"])
		marker.line_es = data.text_es
		marker.line_en = data.text_en
		marker.look = data.look
		# el-fallo: a POI's sign knows its POI, whose read effects the host lands on its reader.
		marker.poi_id = data.poi_id
		var thing: Vector2i = DecorArtData.standard().words_on(built, built.signs[index])
		if thing != DecorArtData.NOWHERE:
			marker.write_on_thing(IslandLayout.cell_center(thing))
		elif data.look.is_empty():
			_give_depth(marker, built.signs[index]["cell"])
		_session.add_child(marker)


# ultima-vuelta: nobody is lost behind the bench or a plain board, nor what lies there (DecorArtData.depth_at).
func _give_depth(thing: Node2D, cell: Vector2i) -> void:
	(thing.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook).depth = DecorArtData.standard().depth_at(built, cell)


# The palms' counts on every peer: the host sends them and a client applies them (structure-state-sync
# design D5). It goes with the rest of the island's furniture when the party travels.
func _place_palm_sync() -> void:
	var sync := PalmSync.new()
	sync.name = PALM_SYNC_NAME
	_session.add_child(sync)
	# A client holds a palm to the most a full party's palm can hold (la-travesia "Per head").
	var full := DifficultyScaling.for_players(NetPeers.MAX_PLAYERS)
	var most: Array[int] = []
	for count: int in built.palm_coconuts:
		most.append(full.consumables(count))
	sync.setup(_session, palms, most)


# The layout's chest, named the same on every peer (secret-cay "Empty chest").
func _place_chest() -> void:
	if built.chest.x < 0:
		return
	var chest := CHEST_SCENE.instantiate() as Chest
	chest.note_id = layout.chest_item_id
	chest.position = IslandLayout.cell_center(built.chest)
	_session.add_child(chest)


## Every peer: a raft that ended its crossing intact lies on the build site with the integrity it
## has left, and can be launched again. The empty site it replaces goes. Nothing for a broken raft
## or a layout with no site.
func beach_raft(integrity: float) -> void:
	if built.raft_site.x < 0 or integrity <= 0.0 or _session == null:
		return
	var site := _session.get_node_or_null(NodePath(RAFT_SITE_NAME))
	if site != null:
		_session.remove_child(site)
		site.queue_free()
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = RAFT_NAME
	raft.climate = climate
	raft.position = IslandLayout.cell_center(built.raft_site)
	_session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", RAFT_RECIPE_ID) as RecipeData)
	# on_built gives the recipe's full integrity: the beached raft has what the crossing left.
	raft.integrity = integrity


## Host: the beached raft keeps the fittings its crossing left on it (island-stop "Fittings ride
## with the raft"); nothing without a beached raft or fittings.
func refit_raft(fitted: Array[StringName]) -> void:
	var raft := _session.get_node_or_null(NodePath(RAFT_NAME)) as Raft if _session != null else null
	if raft != null and not fitted.is_empty():
		raft.refit(fitted)


## Host (el-cajon): the beached raft's locker gets back the stacks that crossed with it; nothing
## without a beached raft (they are lost with it).
func restock_raft(stacks: Array[InventorySlot]) -> void:
	var raft := _session.get_node_or_null(NodePath(RAFT_NAME)) as Raft if _session != null else null
	if raft != null and not stacks.is_empty():
		raft.restock(stacks)


## Host (fogon-a-bordo): the beached raft's stove takes back what crossed on it; nothing without a
## beached raft or a stove state.
func restove_raft(state: Dictionary) -> void:
	var raft := _session.get_node_or_null(NodePath(RAFT_NAME)) as Raft if _session != null else null
	if raft != null and not state.is_empty():
		raft.restove(state)


## las-noventa-millas (island-generation "A landing with no raft"), host: the chain's raftless kit
## goes in the raft's build site, each item up to what the party's raft needs. Returns the units put in.
func lay_raftless_kit() -> int:
	if built.raft_site.x < 0 or _session == null or not _session.multiplayer.is_server():
		return 0
	var chain: ChainData = _chain_data()
	if chain == null or chain.raftless_kit.is_empty():
		return 0
	var site := _session.get_node_or_null(NodePath(RAFT_SITE_NAME)) as BuildSite
	return site.put_in(chain.raftless_kit) if site != null else 0


## Host (los-restos, crossing "Salvage from a raft lost to the landing"): the raft came ashore but the
## landing wore it to nothing. The fresh site holds what was left of it (`kit`, never past what the
## site asks), and what its cajón carried (`cargo`) lies on the land round the site, one pick-up per
## stack with the uses and freshness it had; a sealed bundle comes out opened, its stacks loose and
## its cloth (a cooler's: the empty cooler) beside them, as opening it gives. Returns the pick-ups
## laid. Nothing on a client or without a site. lo-que-el-ciclon-se-lleva: they fly out of what is breaking at
## `out_of`, when it is given.
func salvage_raft(kit: Dictionary[StringName, int], cargo: Array[InventorySlot], out_of: Vector2 = Vector2.INF) -> Array[WorldItem]:
	var laid: Array[WorldItem] = []
	if built.raft_site.x < 0 or _session == null or not _session.multiplayer.is_server():
		return laid
	var site := _session.get_node_or_null(NodePath(RAFT_SITE_NAME)) as BuildSite
	if site != null:
		site.put_in(kit)
	var stacks: Array[InventorySlot] = []
	for stack: InventorySlot in cargo:
		if stack.bundle.is_empty():
			stacks.append(stack)
			continue
		stacks.append_array(stack.bundle)
		# la-nevera: beside them what opening the bundle leaves, by its kind (the cloth, the cooler).
		var leaves: StringName = Jaba.kind_for(stack.item_id).leaves_item_id
		if not leaves.is_empty():
			var rag := InventorySlot.new()
			rag.item_id = leaves
			rag.count = 1
			stacks.append(rag)
	stacks = stacks.filter(func(stack: InventorySlot) -> bool: return not stack.is_empty() and stack.count > 0)
	var cells: Array[Vector2i] = salvage_cells(stacks.size())
	for i: int in stacks.size():
		var stack: InventorySlot = stacks[i]
		var item := _session.spawn_pickup(stack.item_id, stack.count, IslandLayout.cell_center(cells[i % cells.size()]), 0.0, out_of)
		if item == null:
			continue
		item.uses_left = stack.uses_left if stack.uses_left > 0 else -1
		item.spoil_left_s = stack.spoil_left_s
		laid.append(item)
	return laid


## la-soga-que-quedaba, host: beside a beached raft too loose to launch, the chain's loose-raft kit
## lies on the nearest land, one pick-up per item. Nothing beside a raft that can set out, nor on a
## chain without the kit. Returns the pick-ups laid.
func lay_loose_raft_kit(raft_integrity: float) -> Array[WorldItem]:
	var chain: ChainData = _chain_data()
	if chain == null or raft_integrity <= 0.0 or not IslandRoutes.too_loose(raft_integrity):
		return []
	var stacks: Array[InventorySlot] = []
	for id: StringName in chain.loose_raft_kit:
		var stack := InventorySlot.new()
		stack.item_id = id
		stack.count = chain.loose_raft_kit[id]
		stacks.append(stack)
	return salvage_raft({}, stacks)


## los-restos: up to `wanted` cells to lay what came ashore on: the land cells a player walks to from
## the raft site, nearest first, then in reading order; the site's own cell when there is none.
func salvage_cells(wanted: int) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	if built.raft_site.x < 0 or wanted <= 0:
		return found
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.raft_site)
	for cell: Vector2i in walk:
		if walk[cell] > 0 and IslandLayout.LAND.has(built.terrain.terrain_at(cell)):
			found.append(cell)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if walk[a] != walk[b]:
			return walk[a] < walk[b]
		return a.y < b.y or (a.y == b.y and a.x < b.x))
	if found.is_empty():
		found.append(built.raft_site)
	return found.slice(0, wanted)


# Host: the creature spawner runs the island's crabs, gulls and shark. Clients only receive them.
func _place_creatures() -> void:
	var spawner := CreatureSpawner.new()
	spawner.name = CREATURES_NAME
	spawner.auto_party = true
	_session.add_child(spawner)
	spawner.stage = Journey.stage(journey_index)
	spawner.journey_index = journey_index
	spawner.setup(_session, layout, null, built)
	spawner.start()


# A fresh, empty site for the raft (named the same on every peer; the built raft takes the name Raft).
func _place_raft_site() -> void:
	if built.raft_site.x < 0:
		return
	# Loaded here, not with the script: a site and an island name each other, and a scene preloaded in that ring
	# can come out empty.
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.name = RAFT_SITE_NAME
	site.recipe = GameState.content.get_entry(&"recipes", RAFT_RECIPE_ID) as RecipeData
	site.party_scaled = true
	site.climate = climate
	site.synced = true
	site.structure_name = RAFT_NAME
	site.position = IslandLayout.cell_center(built.raft_site)
	_session.add_child(site)
	if _session.multiplayer.is_server():
		site.set_party(_raft_crew(_builders().size()))


# A launched raft is used up and a fresh site takes its place, so whoever stays can build again. An
# unfinished mend or fitting on it ends first, giving its deposits back (island-stop).
func _on_route_started(route_id: StringName, peer_ids: Array[int]) -> void:
	# los-rumbos: a crossing has left by any route, so the party's heading holds until the next island.
	var keeper := IslandTravel.of(_session)
	if keeper != null:
		keeper.lock_heading()
	# tarp-sail, gulf-stream: the raft's variants (under sail, in the Gulf Stream) launch it too.
	var route := GameState.content.get_entry(&"routes", route_id) as RouteData
	if route == null or route.starter_kind != RouteData.StarterKind.BUILD_SITE or route.starter_id != RAFT_RECIPE_ID:
		for peer: int in peer_ids:
			var rider := _session.body(peer)
			if rider != null:
				_bring_back(_session.player_name(peer), rider.inventory.totals())
		return
	var raft := _session.get_node_or_null(NodePath(RAFT_NAME))
	if raft is Raft:
		(raft as Raft).end_job()
		# lo-pesao: one heavy find beside the raft crosses with it (a drum its job gave back too).
		var heavy := HeavyLoads.of(_session)
		if heavy != null:
			heavy.tell_aboard(raft as Raft)
			heavy.load_cargo(raft as Raft)
		# el-cajon: the locker's stacks cross with the raft (the island keeper holds them at sea).
		# fogon-a-bordo: the stove and its pot cross too (IslandRoutes read them as the route started).
		var cargo: Array[InventorySlot] = (raft as Raft).unload_for_crossing()
		var travel := IslandTravel.of(_session)
		if travel != null and _session.multiplayer.is_server():
			travel.stow_cargo(route_id, cargo)
	if raft != null:
		_session.remove_child(raft)
		raft.queue_free()
	_place_raft_site()
	if raft != null:
		_help_who_stayed(peer_ids)


## la-balsa-de-los-que-quedan: the living, connected players who can still build here: not left by a
## route, at sea, waiting on the next shore or held off the island. `with_dropped` adds the dropped,
## who may come back.
func _builders(with_dropped: bool = false) -> Array[PlayerBody]:
	var here: Array[PlayerBody] = []
	for peer: int in _session.peer_ids():
		var player := _session.body(peer)
		if player != null and CoopSession.is_alive(player) and (with_dropped or not _session.is_dropped(peer)) and not _session.off_island(peer):
			here.append(player)
	return here


# la-balsa-de-los-que-quedan (island-generation "The sea brings what the next raft needs"): a raft left
# with some of the party. The host lays again, on the cells they were found on, the raft materials the
# island had, as far as those who stayed fall short of a raft for them with what still lies there and
# what they carry. Each of them reads it on their own screen. Nothing where the island never laid a
# raft's materials (the last bar), and nothing when everyone left (always, with 1 player).
func _help_who_stayed(gone: Array[int] = []) -> void:
	var here: Array[PlayerBody] = _builders(true)
	var recipe := GameState.content.get_entry(&"recipes", RAFT_RECIPE_ID) as RecipeData
	if here.is_empty() or built.raft_site.x < 0 or not _lays_a_raft(recipe):
		return
	if here.has(_session.body(_session.multiplayer.get_unique_id())):
		var locale: String = CoopSession.locale_of(_session)
		var names := PackedStringArray()
		for peer: int in gone:
			names.append(_session.player_name(peer))
		var key: StringName = LEFT_BEHIND if names.size() < 2 else LEFT_BEHIND_MORE
		NoteLabel.show_read(_session, HudText.load_default().line(key, locale) % RouteStay.said(names, locale))
	if not _session.multiplayer.is_server():
		return
	var asked: Dictionary[StringName, int] = DifficultyScaling.for_players(_raft_crew(here.size())).crewed(recipe).inputs
	for id: StringName in asked:
		var short: int = asked[id]
		for player: PlayerBody in here:
			short -= player.inventory.count_id(id)
		for item: WorldItem in laid_pickups():
			if item.item_id == id:
				short -= item.count
		_lay_again(id, short)


# uno-se-apura, host: a friend rowed away by the guard comes back with an empty bag, so they still count.
func _on_bag_taken(peer: int, bag: Dictionary[StringName, int]) -> void:
	if not _session.has_left(peer):
		_bring_back(_session.player_name(peer), bag)


# uno-se-apura, host: a friend who left the run took their bag with them.
func _on_player_leaving(peer: int, body: PlayerBody) -> void:
	if not _session.off_island(peer):
		_bring_back(_session.player_name(peer), body.inventory.totals(), body)


# uno-se-apura (island-generation "The sea brings what the next raft needs"), host: raft materials left the
# island in the bag of `who`, one of several. The sea lays them again on the cells they were found on, never
# more than went, as far as those who stay fall short of a raft with what the site holds, what they carry and
# what lies about. Nothing with a raft standing, or with 1 player.
func _bring_back(who: String, bag: Dictionary[StringName, int], leaving: PlayerBody = null) -> void:
	if not is_inside_tree() or is_queued_for_deletion() or not is_instance_valid(_session) or not _session.multiplayer.is_server() or built.raft_site.x < 0:
		return
	var here: Array[PlayerBody] = _builders(true)
	here.erase(leaving)
	var site := _session.get_node_or_null(NodePath(RAFT_SITE_NAME)) as BuildSite
	var recipe := GameState.content.get_entry(&"recipes", RAFT_RECIPE_ID) as RecipeData
	if here.is_empty() or site == null or site.built or not _lays_a_raft(recipe):
		return
	# lo-prometido: everybody the guard rowed away is set ashore again with an empty bag, so they all count. Not one the
	# cutter rammed at sea: they wait for the next island.
	var coming_back: int = 0
	for peer: int in _session.peer_ids():
		var other := _session.body(peer)
		if other != null and other != leaving and other.taken and CoopSession.is_alive(other) and not here.has(other) and not _session.has_left(peer):
			coming_back += 1
	var asked: Dictionary[StringName, int] = DifficultyScaling.for_players(_raft_crew(here.size() + coming_back)).crewed(recipe).inputs
	var laid: bool = false
	for id: StringName in asked:
		var short: int = asked[id] - site.deposited.get(id, 0)
		for player: PlayerBody in here:
			short -= player.inventory.count_id(id)
		for node: Node in _session.pickups.get_children():
			var item := node as WorldItem
			if item != null and item.item_id == id and not item.is_queued_for_deletion():
				short -= item.count
		laid = _lay_again(id, mini(short, bag.get(id, 0))) or laid
	if laid:
		_session.show_tide_back.rpc(who)


# Host: lays up to `short` of item `id` on the cells the island first laid it on and that are bare now.
func _lay_again(id: StringName, short: int) -> bool:
	var laid: bool = false
	for entry: Dictionary in _placed:
		if short <= 0:
			break
		var spec: Dictionary = entry["spec"]
		var node: Variant = entry["node"]
		if spec["item_id"] != id or (is_instance_valid(node) and not (node as Node).is_queued_for_deletion()):
			continue
		var count: int = mini(short, spec["count"])
		entry["node"] = _session.spawn_pickup(id, count, IslandLayout.cell_center(spec["cell"]), _harvest_hold(spec))
		short -= count
		laid = true
	return laid


# Whether this island's own pick-ups hold every item `recipe` asks for. The same on every peer.
func _lays_a_raft(recipe: RecipeData) -> bool:
	var stock: Dictionary[StringName, int] = stock_of(built.pickups)
	for id: StringName in recipe.inputs:
		if stock.get(id, 0) <= 0:
			return false
	return true


## Host: lays down every pick-up, one per placed entry, carrying the units the party gets
## (`party_pickups`), shares the party's coconuts round the palms and sets what the raft site asks
## (la-travesia "Per head" and "The ramp"). From then on the host checks the party once a second: a
## player who joins brings their share. The layout and its hash never change.
func place_pickups(session: CoopSession) -> void:
	_session = session
	# salpreso, enredado (island-generation "Salt crusts and the old net"): host-laid pick-ups, laid
	# here with the rest and not in `furnish`, which a client runs before it knows it is one.
	if not _food_laid:
		_food_laid = true
		FoodSpots.furnish(session, built, layout, journey_index)
		# wreck-repair, gulf-stream: what the offered routes ask for, laid to be found.
		var routes := session.get_node_or_null(NodePath(ROUTES_NAME)) as IslandRoutes
		if routes != null:
			RouteFinds.furnish(session, built, layout, journey_index, routes.offered)
		# agua-dulce: the solar still's nailon by the reef's empty raft, one per player there now.
		NailonFinds.furnish(session, built, layout, journey_index, session.island_difficulty().players)
		# fruta-roja: the identify game's plants on the dune and the scrub, after the furnishings and on
		# cells the layout's own pick-ups (laid by _grow_party below) never use.
		Matas.furnish(session, built, layout, journey_index)
		# la-marea-roja: a red-tide run's reefs poison their seafood; any other island clears it.
		MareaRoja.mark(session, layout)
		# la-marea-viva: a king-tide run's sandbar floods half of each day; any other island clears it.
		MareaViva.mark(session, layout)
		# el-cayo-real: the secret's piece this island holds on a run that has one.
		_lay_secret_piece(session)
	_grow_party(session.island_difficulty().players)
	# After this frame, when everybody who lands stands where they land.
	_deal_errands.call_deferred()
	# el-domino (island-generation "The dominoes night"): the box at camp when its set piece stands here,
	# after every other pick-up, on its own dice; once a run (its flag), so a later call lays nothing.
	DominoNight.lay_box(session, built, journey_index, Journey.is_last(journey_index), layout.off_graph)
	if _party_clock == null and is_inside_tree():
		_party_clock = Timer.new()
		_party_clock.wait_time = PARTY_CHECK_S
		_party_clock.timeout.connect(_on_party_check)
		add_child(_party_clock)
		_party_clock.start()


# Host, el-cayo-real: lays the map or the compass when the run's secret puts one on this journey island.
func _lay_secret_piece(session: CoopSession) -> void:
	var hunt := session.get_node_or_null(NodePath(SecretHunt.NAME)) as SecretHunt
	# la-clave (secret-cay "Existence roll"): a run started from a clave never holds the secret, whatever its number
	# rolls, or a friend's lucky trip would be passed round. The secret has dice of its own: nothing else moves.
	if hunt == null or layout.off_graph or RunKind.of(session) == RunKind.Kind.CLAVE:
		return
	var run_seed_value: Variant = session.world_state.get("run_seed", 0)
	var piece: StringName = SecretRun.piece_at(run_seed_value if run_seed_value is int else 0, journey_index, hunt.tuning)
	if piece.is_empty() or SecretRun.was_taken(session, piece):
		return
	var cell: Vector2i = SecretRun.spot_for(built, piece, hunt.tuning, BuriedCaches.layout_seed(layout, journey_index))
	if cell.x >= 0:
		hunt.place_one(piece, cell, hunt.tuning.compass_spot_kind)


## The island's ramp stage (Journey.stage of its index).
func stage() -> int:
	return Journey.stage(journey_index)


## `pickups` (in reading order, one entry each, same order and size) with the units a party gets at
## ramp `stage`. For each item: food (an item tagged FOOD) gets `scaling.consumables` of the
## island's units of it; water (tagged WATER and not FOOD: the seep's cups) `scaling.water_cups`;
## an item the raft asks more of per player (`scaling.raft_extra`), on an island `with_raft_site`,
## that many more. Units added go one at a time round the item's cells in reading order; units taken
## come off its last cells first (a cell may be left with 0 and is then not laid). With 1 player at
## stage 0 nothing changes (la-sequia: the reefs thin from stage 1). A layout's `scaling` field is no longer read: this is the one rule.
## la-experiencia: `extras` (item id -> units, Experiencia.island_extras) adds that many more of an
## item the island already lays; an item it does not lay gets none.
static func party_pickups(pickups: Array[Dictionary], scaling: DifficultyScaling, stage: int = 0, with_raft_site: bool = true, catalog: ContentCatalog = null, extras: Dictionary[StringName, int] = {}) -> Array[Dictionary]:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var result: Array[Dictionary] = []
	var cells_of: Dictionary[StringName, Array] = {}
	for i: int in pickups.size():
		result.append(pickups[i].duplicate())
		var id: StringName = pickups[i]["item_id"]
		if not cells_of.has(id):
			cells_of[id] = []
		cells_of[id].append(i)
	var raft_extra: Dictionary[StringName, int] = scaling.raft_extra() if with_raft_site else ({} as Dictionary[StringName, int])
	for id: StringName in cells_of:
		var indexes: Array = cells_of[id]
		var base: int = 0
		for i: int in indexes:
			base += pickups[i]["count"]
		var wanted: int = base
		var item := content.get_entry(&"items", id) as ItemData
		if item != null and item.tags.has(DataEnums.ItemTag.FOOD):
			wanted = scaling.consumables(base, stage)
		elif item != null and item.tags.has(DataEnums.ItemTag.WATER):
			wanted = scaling.water_cups(base, stage)
		wanted += raft_extra.get(id, 0) + extras.get(id, 0)
		var at: int = 0
		while wanted > base:
			result[indexes[at % indexes.size()]]["count"] += 1
			base += 1
			at += 1
		at = indexes.size() - 1
		while wanted < base and at >= 0:
			var spec: Dictionary = result[indexes[at]]
			var take: int = mini(spec["count"], base - wanted)
			spec["count"] -= take
			base -= take
			at -= 1
	return result


## sin-regalo: the units of each item in `pickups` (one entry per cell, as party_pickups returns).
static func stock_of(pickups: Array[Dictionary]) -> Dictionary[StringName, int]:
	var stock: Dictionary[StringName, int] = {}
	for spec: Dictionary in pickups:
		var id: StringName = spec["item_id"]
		stock[id] = int(stock.get(id, 0)) + int(spec["count"])
	return stock


## The coconuts each palm holds for a party at ramp `stage`: `scaling.consumables` of the layout's
## total, shared round the palms in layout order as the layout shares them. la-experiencia: `extra`
## more coconuts are shared with them.
static func party_coconuts(palm_coconuts: Array[int], scaling: DifficultyScaling, stage: int = 0, extra: int = 0) -> Array[int]:
	var total: int = 0
	for count: int in palm_coconuts:
		total += count
	var shared: Array[int] = []
	if palm_coconuts.is_empty():
		return shared
	var wanted: int = scaling.consumables(total, stage) + maxi(extra, 0)
	for i: int in palm_coconuts.size():
		shared.append(wanted / palm_coconuts.size() + (1 if i < wanted % palm_coconuts.size() else 0))
	return shared


# Host, de-a-dos: once an island, who of the party takes which place at the raft, by what the
# island laid near where they landed.
func _deal_errands() -> void:
	if not _errands_open or not is_instance_valid(_session) or not _session.is_inside_tree():
		return
	var site := _session.get_node_or_null(NodePath(RAFT_SITE_NAME)) as BuildSite
	var party: Array[PlayerBody] = _builders()
	if party.is_empty():
		return
	_errands_open = false
	if site == null or site.built or party.size() < 2:
		return
	var starts: Dictionary[int, Vector2i] = {}
	for player: PlayerBody in party:
		starts[_session.peer_of(player)] = player.cell()
	var things: Dictionary[StringName, Array] = {}
	for item: WorldItem in laid_pickups():
		if site.recipe.inputs.has(item.item_id):
			var cells: Array = things.get_or_add(item.item_id, [])
			for unit: int in item.count:
				cells.append(CreatureNav.cell_of(item.position))
	site.set_turns(ErrandDeal.deal(starts, things, site.recipe, built.terrain, built.size))


# Host: for how many the raft of `builders` is built. lo-que-dice-la-regla: for one on an island off the journey (the
# secret cay), whose materials are the same for any party and are all there is to leave with.
func _raft_crew(builders: int) -> int:
	return 1 if layout.off_graph else builders


# Host: lays what a party of `players` gets beyond what is already laid (everything, the first
# time), and tells the raft site its crew. A smaller party takes nothing back.
func _grow_party(players: int) -> void:
	var site := _session.get_node_or_null(NodePath(RAFT_SITE_NAME)) as BuildSite
	if site != null:
		# la-balsa-de-los-que-quedan: a raft for who is still here, not for who already left.
		site.set_party(_raft_crew(_builders().size()))
	if players <= _party_laid:
		return
	_party_laid = players
	# An off-graph layout (the secret cay) is never scaled (coop-networking "Difficulty scaling"): its
	# contents are the same for 1 to 4 players and no stage thins it.
	var scaling := DifficultyScaling.for_players(1 if layout.off_graph else players)
	var at_stage: int = 0 if layout.off_graph else stage()
	var with_site: bool = built.raft_site.x >= 0
	# la-experiencia, sin-regalo: the run's level grows the journey's driftwood and coconuts by a
	# share of what the island lays of them for this party at this stage (the pick-ups and the palms
	# each by their own), never the secret cay's.
	var extras: Dictionary[StringName, int] = {}
	var extra_nuts: int = 0
	var level: int = Experiencia.run_level()
	if not layout.off_graph and level > 0:
		extras = Experiencia.island_extras(level, stock_of(party_pickups(built.pickups, scaling, at_stage, with_site)))
		var palm_stock: int = 0
		for count: int in party_coconuts(built.palm_coconuts, scaling, at_stage):
			palm_stock += count
		extra_nuts = Experiencia.extra_units(level, Experiencia.tuning().palm_item_id, palm_stock)
	var wanted: Array[Dictionary] = party_pickups(built.pickups, scaling, at_stage, with_site, null, extras)
	if not layout.off_graph and Journey.is_last(journey_index):
		wanted.append_array(last_bar_finds(built, Experiencia.last_bar_units(level, players)))
	if _laid.is_empty():
		_laid.resize(wanted.size())
		_laid.fill(0)
	for i: int in wanted.size():
		var more: int = wanted[i]["count"] - _laid[i]
		if more <= 0:
			continue
		var spec: Dictionary = wanted[i].duplicate()
		spec["count"] = more
		_laid[i] += more
		_placed.append({"spec": spec, "node": _session.spawn_pickup(spec["item_id"], more, IslandLayout.cell_center(spec["cell"]), _harvest_hold(spec))})
	var nuts: Array[int] = party_coconuts(built.palm_coconuts, scaling, at_stage, extra_nuts)
	if _palm_given.is_empty():
		# The palms start with the layout's counts on every peer; the host moves them to the party's.
		_palm_given.assign(built.palm_coconuts)
	for i: int in mini(nuts.size(), palms.size()):
		var change: int = nuts[i] - _palm_given[i]
		# The first laying may thin a palm (the ramp); after it a palm only gains.
		if change > 0 or (_first_laying and change < 0):
			palms[i].coconuts = maxi(palms[i].coconuts + change, 0)
			_palm_given[i] = nuts[i]
	_first_laying = false


## la-mano-del-mar: what the sea leaves a player it knows on the run's last bar: `units` by item id, one
## at a time beside the wrack line's driftwood, item by item. An entry per spot and item, the same ones
## whatever the units (some hold 0). None on an island with palms, which has its own.
static func last_bar_finds(on: IslandLayout, units: Dictionary[StringName, int]) -> Array[Dictionary]:
	var finds: Array[Dictionary] = []
	if units.is_empty() or not on.palm_coconuts.is_empty():
		return finds
	var taken: Dictionary[Vector2i, bool] = {}
	for spec: Dictionary in on.pickups:
		taken[spec["cell"]] = true
	for id: StringName in units:
		var spots: Array[Dictionary] = []
		for spec: Dictionary in on.pickups:
			if spec["item_id"] != &"driftwood":
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var cell: Vector2i = spec["cell"] + step
				if not taken.has(cell) and on.terrain.terrain_at(cell) == on.terrain.terrain_at(spec["cell"]):
					taken[cell] = true
					var find: Dictionary = spec.duplicate()
					find["item_id"] = id
					find["count"] = 0
					find["cell"] = cell
					spots.append(find)
					break
		for i: int in (units[id] if not spots.is_empty() else 0):
			spots[i % spots.size()]["count"] += 1
		finds.append_array(spots)
	return finds


# tuning-pass-1 "Harvest holds": the hold of a pick-up, from its set and item (CraftingTuning).
static func _harvest_hold(spec: Dictionary) -> float:
	return HARVEST_TUNING.harvest_hold(spec.get("group", &""), spec["item_id"])


## Host, los-otros-balseros: the pick-ups the island itself laid that still lie there (what a player put
## down, a kill's loot and a rule's finds are not among them).
func laid_pickups() -> Array[WorldItem]:
	var lying: Array[WorldItem] = []
	for entry: Dictionary in _placed:
		var node: Variant = entry["node"]
		if is_instance_valid(node) and node is WorldItem and not (node as WorldItem).is_queued_for_deletion():
			lying.append(node as WorldItem)
	return lying


func _on_party_check() -> void:
	if is_instance_valid(_session) and _session.is_inside_tree() and _session.multiplayer.is_server():
		_grow_party(_session.island_difficulty().players)
		# The first island is laid while its party is still in the lobby.
		_deal_errands()


# Puts back every taken pick-up whose respawn is `trigger`. One still lying on its cell is never
# doubled; la-piedra: after a squall one taken in part is topped up to its laid count (a rain pool
# half drunk is full again), the count syncing to every peer. el-ciclon: after the hurricane each
# HURRICANE pick-up comes back at its loot row's `respawn_multiplier` times its laid count (the
# wreck field's x3): laid anew when taken, topped up when still lying.
# lo-que-el-ciclon-se-lleva: one that the hurricane has laid already (`_lay_storm_finds`) is not laid twice; what it
# still lays at its end may be `blown_in`.
func _refill(session: CoopSession, trigger: int, blown_in: bool = false) -> void:
	for entry: Dictionary in _placed:
		var spec: Dictionary = entry["spec"]
		if (trigger >= 0 and spec["respawn"] != trigger) or entry.get(BY_STORM, false):
			continue
		var count: int = _storm_count(spec, trigger)
		var node: Variant = entry["node"]
		var lying: bool = is_instance_valid(node) and not (node as Node).is_queued_for_deletion()
		if not lying:
			entry["node"] = session.spawn_pickup(spec["item_id"], count, IslandLayout.cell_center(spec["cell"]), _harvest_hold(spec), _blown_in_from(spec["cell"]) if blown_in else Vector2.INF)
		elif (trigger == DataEnums.RespawnTrigger.SQUALL or trigger == DataEnums.RespawnTrigger.HURRICANE) and node is WorldItem and (node as WorldItem).count < count:
			(node as WorldItem).count = count


# Host, lo-que-el-ciclon-se-lleva: what the hurricane leaves comes back now where `due` says so of its cell, as the
# storm's end would lay it (StormFinds asks, as the sea goes back).
func _lay_storm_finds(due: Callable) -> void:
	var storm: WeatherData = HurricaneKeeper.of(_session).weather
	for entry: Dictionary in _placed:
		var spec: Dictionary = entry["spec"]
		if entry.get(BY_STORM, false) or (spec["respawn"] != DataEnums.RespawnTrigger.SQUALL and spec["respawn"] != storm.respawn_trigger):
			continue
		var node: Variant = entry["node"]
		if (is_instance_valid(node) and not (node as Node).is_queued_for_deletion()) or not due.call(spec["cell"]):
			continue
		entry["node"] = _session.spawn_pickup(spec["item_id"], _storm_count(spec, spec["respawn"]), IslandLayout.cell_center(spec["cell"]), _harvest_hold(spec))
		entry[BY_STORM] = true


# How many of `spec` the storm whose trigger is `trigger` leaves.
static func _storm_count(spec: Dictionary, trigger: int) -> int:
	var count: int = spec["count"]
	return maxi(ceili(float(count) * respawn_multiplier(spec)), count) if trigger == DataEnums.RespawnTrigger.HURRICANE else count


# Where the last gust throws the find of `cell` in from: a place in somebody's view that no water uncovers.
func _blown_in_from(cell: Vector2i) -> Vector2:
	var finds := _session.get_node_or_null(NodePath(StormFinds.NAME)) as StormFinds
	if finds == null or not finds.is_inland(cell):
		return Vector2.INF
	return IslandLayout.cell_center(cell) + StormFinds.BLOWN_IN_PX


## el-ciclon: the respawn multiplier of a laid pick-up `spec`: the `respawn_multiplier` of its POI's
## loot row for that item (its group names the POI), else 1.
static func respawn_multiplier(spec: Dictionary) -> float:
	var poi := GameState.content.get_entry(&"pois", spec.get("group", &"")) as PoiData
	if poi == null:
		return 1.0
	for entry: SpawnEntryData in poi.loot:
		if entry != null and entry.ref_id == spec.get("item_id", &"") and entry.respawn == spec.get("respawn", -1):
			return maxf(entry.respawn_multiplier, 1.0)
	return 1.0


# island-generator design §7: when dawn begins, the host puts back every taken DAILY pick-up (the
# reef's seep). A client runs this too and places nothing.
func _on_phase_changed(phase: DataEnums.DayPhase) -> void:
	if phase != DataEnums.DayPhase.DAWN:
		return
	if is_instance_valid(_session) and _session.multiplayer.is_server():
		_refill(_session, DataEnums.RespawnTrigger.DAILY)


# The end of a storm lays its pick-ups again on the host: every storm's rain lays the SQUALL ones (as
# the squall's end always did), and one whose own hook is another (the hurricane's HURRICANE) lays
# those too.
func _on_weather_changed(weather_id: StringName) -> void:
	var was: StringName = _weather_id
	_weather_id = weather_id
	if was == weather_id or was.is_empty():
		return
	var ended := GameState.content.get_entry(&"weather", was) as WeatherData
	if ended == null or not ended.is_storm:
		return
	if is_instance_valid(_session) and _session.multiplayer.is_server():
		var keeper: HurricaneKeeper = HurricaneKeeper.of(_session)
		var big: bool = keeper != null and keeper.weather == ended
		_refill(_session, DataEnums.RespawnTrigger.SQUALL, big)
		if ended.respawn_trigger != DataEnums.RespawnTrigger.NEVER and ended.respawn_trigger != DataEnums.RespawnTrigger.SQUALL:
			_refill(_session, ended.respawn_trigger, big)
		for entry: Dictionary in _placed:
			entry.erase(BY_STORM)


# el-ciclon (weather-daynight "Hurricane boss" D8): the storm came in on this peer. On the host every
# solar still and rain catcher of the island goes with what it held, in a puff of dust on every peer.
# A tied raft loses the tuning's damage down to its floor (the host's, sent with its state). An untied
# one is smashed on every peer as a launch takes it (its job ends, a fresh build site takes its
# place), and on the host its locker's stacks and the tuning's leftovers lie on the land round the site.
# el-bote-amarrado: on the host, a carrier tied against the storm (the family's boat) that was not
# tied is lost, on every peer through the island's routes.
# lo-que-el-ciclon-se-lleva: each peer sees what goes go (StormTaken), and the site that comes in a raft's place
# after it. A client's catchers stand until the host's word comes, a moment later: they are hidden till then.
func _on_hurricane_came_in() -> void:
	if not is_instance_valid(_session):
		return
	var host: bool = _session.multiplayer.is_server()
	var tuning := HurricaneTuning.standard()
	for group: StringName in [SolarStill.GROUP, RainCatcher.GROUP]:
		for node: Node in get_tree().get_nodes_in_group(group):
			if node is Node2D and not node.is_queued_for_deletion() and CoopSession.of(node) == _session:
				StormTaken.take(_session, node as Node2D)
				if host:
					_session.show_kill((node as Node2D).global_position)
					node.queue_free()
				else:
					(node as Node2D).hide()
	if host:
		var routes := _session.get_node_or_null(NodePath(ROUTES_NAME)) as IslandRoutes
		if routes != null:
			routes.storm_came_in()
	var raft := _session.get_node_or_null(NodePath(RAFT_NAME)) as Raft
	if raft == null:
		return
	if raft.tied:
		if host:
			raft.storm_damage(tuning.tied_damage, tuning.tied_floor)
		return
	var taken: StormTaken = StormTaken.take(_session, raft)
	var cargo: Array[InventorySlot] = []
	if host:
		raft.end_job()
		cargo = raft.unload_for_crossing()
		_session.show_kill(raft.global_position)
	_session.remove_child(raft)
	raft.queue_free()
	_place_raft_site()
	if taken != null:
		taken.veil(_session.get_node_or_null(NodePath("%s/%s" % [RAFT_SITE_NAME, StructureLook.NODE_NAME])) as CanvasItem)
	if not host:
		return
	for id: StringName in tuning.smash_leftovers:
		var left := InventorySlot.new()
		left.item_id = id
		left.count = tuning.smash_leftovers[id]
		cargo.append(left)
	var laid: Array[WorldItem] = salvage_raft({} as Dictionary[StringName, int], cargo, IslandLayout.cell_center(built.raft_site))
	# The leftovers are the last stacks laid.
	_mark_leftovers(laid.slice(maxi(laid.size() - tuning.smash_leftovers.size(), 0)))
	smashed_count += 1


## lo-que-iba-en-la-balsa, host: going on with a run, what was still lying of a smashed raft's
## leftovers (item id -> count) lies round the site again.
func lay_leftovers(leftovers: Dictionary) -> void:
	var stacks: Array[InventorySlot] = []
	for id: StringName in leftovers:
		var left := InventorySlot.new()
		left.item_id = id
		left.count = leftovers[id]
		stacks.append(left)
	_mark_leftovers(salvage_raft({} as Dictionary[StringName, int], stacks))


func _mark_leftovers(items: Array[WorldItem]) -> void:
	for item: WorldItem in items:
		item.set_meta(LEFTOVER_META, true)

