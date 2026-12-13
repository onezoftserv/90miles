extends GutTest
## la-tabla (escape-routes "The board"; crossing "Per-rider boards"), with exactly 1 player, offline
## (no hosting, no port, no second peer): the reef rolls the board now and then (never instead of the
## raft), and when it does the island has the rental shack: a workbench in its shade with 1 or 2
## boards, a tarp, hardwood and 2 rope. Rigged at the bench (board, tarp, hardwood, 2 rope, 60 s),
## the board is used in the trade wind (never in calm, never bleeding) and crosses alone, fastest and
## loneliest: sharks ×1.3, drift ×1.5, a squall or a shark throws the rider off, the board is lost on
## arrival. Companions never ride a board; Tomás and Marisol refuse it out loud.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_tabla"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const K := CrossingBeat.Kind
const SHACK: Array[StringName] = [&"tabla_surf", &"tarp", &"hardwood", &"rope"]
## Reef seeds searched for one that rolls the board.
const SEARCH: int = 60

var settings_path: String = UserTmp.path("test_la_tabla_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(100.0)
	WeatherManager.sky.weather.start_weather(&"calm")
	started.clear()


func after_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.start_weather(&"calm")
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


func _npc(id: StringName) -> CompanionData:
	return (GameState.content.get_entry(&"npcs", id) as NpcData).companion


func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"tabla"] as Array[StringName]
	return copy


func _run() -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = _copy()
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	routes = session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


# The first reef seed (island 3) that rolls the board, or 0.
func _board_seed() -> int:
	for run_seed: int in range(1, SEARCH + 1):
		if ReefSamples.island(run_seed).layout.route_ids.has(&"tabla"):
			return run_seed
	return 0


# Every pick-up under `root`, at any depth.
func _finds(root: Node, found: Array[WorldItem] = []) -> Array[WorldItem]:
	for child: Node in root.get_children():
		if child is WorldItem:
			found.append(child as WorldItem)
		_finds(child, found)
	return found


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


func test_the_board_loads_from_data() -> void:
	var route := _route(&"tabla")
	assert_not_null(route)
	assert_eq(route.vessel, DataEnums.Vessel.BOARD)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.PER_SWIMMER, "one rider per board")
	assert_eq(route.starter_kind, RouteData.StarterKind.ITEM_USE)
	assert_eq(route.starter_id, &"tabla_vela")
	assert_false(route.vessel_kept_on_arrival, "the board is lost on arrival")
	assert_eq(route.vessel_integrity, 60)
	assert_eq(route.shark_multiplier, 1.3)
	assert_eq(route.drift_multiplier, 1.5)
	assert_gt(route.current_tiles_per_s, 0.0, "the trade wind pushes east")
	assert_true(route.dump_triggers.has(RouteData.DumpTrigger.SQUALL))
	assert_true(route.dump_triggers.has(RouteData.DumpTrigger.SHARK_ATTACK))
	assert_eq(route.arrival_scatter_tiles, Vector2i(10, 20))
	for other: StringName in [&"raft", &"tarp_sail", &"gulf_stream", &"wreck_repair", &"fishing_boat"]:
		assert_lt(route.duration_s.y, _route(other).duration_s.x + 0.1, "faster than %s" % other)
	var recipe := GameState.content.get_entry(&"recipes", &"vela_tabla") as RecipeData
	assert_eq(recipe.station, RecipeData.Station.WORKBENCH)
	assert_eq(recipe.inputs, {&"tabla_surf": 1, &"tarp": 1, &"hardwood": 1, &"rope": 2} as Dictionary[StringName, int])
	assert_eq(recipe.time_s, 60.0)
	assert_eq(recipe.output_item_id, &"tabla_vela")
	assert_eq(recipe.skill, DataEnums.Skill.BUILDING)
	assert_eq(recipe.skill_speed_multiplier, 2.0, "Mecánico ×2")
	var shack := GameState.content.get_entry(&"pois", &"caseta_alquiler") as PoiData
	assert_true(shack.features.has(PoiData.Feature.WORKBENCH))
	assert_true(shack.features.has(PoiData.Feature.SHADE))
	var looted: Array[StringName] = []
	for entry: SpawnEntryData in shack.loot:
		looted.append(entry.ref_id)
		assert_eq(entry.chance, 1.0, "%s is always there" % entry.ref_id)
	assert_eq(looted, SHACK)
	var row: ChainRouteEntryData = null
	for candidate: ChainRouteEntryData in ReefSamples.chain().routes:
		if candidate.route_id == &"tabla":
			row = candidate
	assert_not_null(row, "the reef rolls the board")
	if row != null:
		assert_false(row.guaranteed, "never instead of the raft")
		assert_eq(row.weight, 0.4, "the mangrove maze's weight (ISLANDS.md)")
		assert_eq(row.starter_poi_id, &"caseta_alquiler")
		assert_true(row.starter_required, "never offered without the shack")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_rolls_the_board_with_its_shack_and_keeps_the_raft() -> void:
	var rolled: int = 0
	for run_seed: int in range(1, 31):
		var generated := ReefSamples.island(run_seed)
		var ids: Array[StringName] = generated.layout.route_ids
		assert_eq(ids[0], &"raft", "seed %d keeps the raft first" % run_seed)
		var built := IslandLayout.build(generated.layout)
		if not ids.has(&"tabla"):
			continue
		rolled += 1
		assert_false(generated.layout.workbench_glyph.is_empty(), "seed %d: the shack's bench" % run_seed)
		assert_true(built.workbench.x >= 0)
		# la-red-fantasma's starter stage: the shack is the route's start, its bench on the anchor.
		assert_eq(generated.layout.route_start_pois.get(&"tabla", &""), &"caseta_alquiler", "seed %d: the shack is the start" % run_seed)
		assert_eq(built.route_starts.get(&"tabla", Vector2i(-1, -1)), built.workbench, "seed %d: the bench on the shack's anchor" % run_seed)
		var near: Dictionary[StringName, int] = {}
		for pickup: Dictionary in built.pickups:
			if SHACK.has(pickup["item_id"]) and Vector2(pickup["cell"]).distance_to(Vector2(built.workbench)) <= 4.5:
				near[pickup["item_id"]] = near.get(pickup["item_id"], 0) + int(pickup["count"])
		assert_between(near.get(&"tabla_surf", 0), 1, 2, "seed %d: one or two boards" % run_seed)
		assert_eq(near.get(&"tarp", 0), 1, "seed %d: a tarp" % run_seed)
		assert_eq(near.get(&"hardwood", 0), 1, "seed %d: hardwood" % run_seed)
		assert_eq(near.get(&"rope", 0), 2, "seed %d: two rope" % run_seed)
		assert_true(built.terrain.shaded.has(built.workbench + Vector2i(1, 1)), "seed %d: shade round the bench" % run_seed)
		assert_true(built.terrain.shaded.has(built.workbench), "seed %d: the bench in its shade" % run_seed)
	gut.p("la-tabla: %d of 30 reefs roll the board" % rolled)
	assert_gt(rolled, 0, "some of the first 30 reefs roll the board")
	assert_lt(rolled, 30, "and most do not")


func test_the_shack_text_round_trips_with_its_bench() -> void:
	var run_seed: int = _board_seed()
	assert_gt(run_seed, 0, "a reef with the board in the first %d" % SEARCH)
	if run_seed == 0:
		return
	var layout := ReefSamples.island(run_seed).layout
	var text: String = IslandLayoutWriter.write(layout)
	assert_true(text.contains("\nbench ="), "the bench is written")
	var back := IslandLayoutWriter.parse(text, GameState.content)
	assert_not_null(back)
	if back != null:
		assert_eq(back.workbench_glyph, layout.workbench_glyph)
		assert_eq(IslandLayoutWriter.digest(back), IslandLayoutWriter.digest(layout))


# la-tabla (island-generation "A required starter", reconciled 2026-12-12 with la-red-fantasma): a
# shack that fits nowhere (an island with no beach) takes the board off the island, bench and all; a
# row that does not require its starter keeps its route, as la-red-fantasma has it.
func test_a_board_whose_shack_fits_nowhere_is_not_offered() -> void:
	var grid := IslandGrid.new(30, 20)
	var terrain: PackedInt32Array = grid.filled(DataEnums.Terrain.DEEP)
	var water: PackedInt32Array = grid.filled(1)
	for y: int in range(4, 16):
		for x: int in range(4, 26):
			terrain[grid.index_of(Vector2i(x, y))] = DataEnums.Terrain.SCRUB
			water[grid.index_of(Vector2i(x, y))] = 0
	var painted: Dictionary = {"grid": grid, "terrain": terrain, "to_water": grid.chebyshev_from(water), "lee_coast": grid.filled(0), "shore_width": 2}
	var chain := ChainData.new()
	var raft := ChainRouteEntryData.new()
	raft.route_id = &"raft"
	raft.guaranteed = true
	var board := ChainRouteEntryData.new()
	board.route_id = &"tabla"
	board.starter_poi_id = &"caseta_alquiler"
	board.starter_required = true
	var loose := ChainRouteEntryData.new()
	loose.route_id = &"turtle"
	loose.starter_poi_id = &"caseta_alquiler"
	chain.routes = [raft, board, loose] as Array[ChainRouteEntryData]
	var placer := PoiPlacer.new(chain, GameState.content, painted)
	var landing: Array[Vector2i] = [Vector2i(4, 10)]
	placer.landing = landing
	placer.walk = placer.grid.chamfer_walk(placer.walkable, landing[0])
	placer.routes = [&"raft", &"tabla", &"turtle"] as Array[StringName]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	placer.place_starters(rng)
	assert_eq(placer.starters.size(), 0, "no beach, no shack")
	assert_eq(placer.starters_missed, [&"tabla", &"turtle"] as Array[StringName])
	assert_eq(placer.routes, [&"raft", &"turtle"] as Array[StringName], "the board goes; a row that does not require its starter stays")
	assert_eq(placer.workbench(), Vector2i(-1, -1), "and no bench")
	assert_eq(placer.failures, PackedStringArray(), "never a failure")


func test_companions_never_ride_a_board_and_the_old_ones_say_why() -> void:
	var board := _route(&"tabla")
	for id: StringName in [&"tomas", &"marisol", &"alfredo", &"papo", &"dayana"]:
		var block := _npc(id)
		assert_not_null(block, id)
		if block == null:
			continue
		assert_false(CompanionKeeper.may_ride(block, board, 1), "%s never rides a board" % id)
	assert_true(CompanionKeeper.refuses(_npc(&"tomas"), board), "Tomás: ni muerto")
	assert_true(CompanionKeeper.refuses(_npc(&"marisol"), board), "Marisol never rides what dumps her")


func test_the_board_is_refused_in_calm_and_spends_nothing() -> void:
	var body := _run()
	body.inventory.add(&"tabla_vela", 1)
	routes.discover_check()
	assert_true(routes.is_discovered(&"tabla"), "found by holding a board")
	var slot: int = _slot_of(body, &"tabla_vela")
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "calm: the use is refused")
	assert_false(routes.start_for(1, &"tabla"), "and the route refuses")
	assert_eq(body.inventory.count_id(&"tabla_vela"), 1, "nothing spent")
	WeatherManager.sky.weather.start_weather(&"brisa")
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	assert_false(routes.start_for(1, &"tabla"), "bleeding: no board")
	assert_eq(body.inventory.count_id(&"tabla_vela"), 1)
	body.meters.set_status(DataEnums.Status.BLEEDING, false)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK)
	assert_true(session.use_for(1, slot, 0, 0), "the trade wind: off on the board")
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"tabla")
	assert_eq(started[0][1], [1], "one rider, one board")
	assert_eq(body.inventory.count_id(&"tabla_vela"), 0, "the board goes with its rider")


func test_on_the_board_sharks_and_drift_and_every_blow_throws_you_off() -> void:
	var crossing := CrossingRig.make(self, &"tabla", 1, 0.0, 60.0, [CrossingRig.beat(5.0, K.SHARK_PASS), CrossingRig.beat(30.0, K.SQUALL)] as Array[RefCounted])
	assert_true(crossing.is_board_route())
	assert_eq(crossing.boards.size(), 1)
	assert_eq(crossing.boards[1].value, 60.0)
	CrossingRig.run(crossing, 4.0)
	assert_almost_eq(crossing.drift.offset_tiles, 4.0 * 1.0 * 1.5 * DriftTuning.standard().steered_factor, 0.05, "aboard: a quarter of the wind, half again")
	CrossingRig.run(crossing, 1.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "the shark throws the rider off")
	var body := crossing.body_of(1)
	var board := crossing.deck_rect_of(1)
	body.global_position = Vector2(board.end.x + 4.0, board.get_center().y)
	CrossingRig.hold(crossing, body, 3.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "back on alone")
	crossing.tie(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "nothing to tie to on a board")
	CrossingRig.run(crossing, 30.0 - crossing.elapsed_s + 0.2)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "the squall throws the rider off")
	assert_almost_eq(_route(&"tabla").shark_multiplier / _route(&"raft").shark_multiplier, 1.3, 0.001, "sharks come for a board more")


func test_solo_rigs_a_board_at_the_shack_and_sails_to_the_next_island() -> void:
	var run_seed: int = _board_seed()
	assert_gt(run_seed, 0, "a reef with the board in the first %d" % SEARCH)
	if run_seed == 0:
		return
	var generated: GeneratedIsland = ReefSamples.dressed(run_seed)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var trip_session := shell.session
	trip_session.world_state["run_seed"] = run_seed
	trip_session.body(1).player_input.enabled = false
	trip_session.travel_to("reef_traps", ReefSamples.INDEX, generated.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, generated.layout.id)
	WeatherManager.sky.start_at(100.0)
	WeatherManager.sky.weather.start_weather(&"calm")
	var body := trip_session.body(1)
	body.set_physics_process(false)
	# The shack: its bench and what lies round it.
	var bench := trip_session.get_node_or_null(NodePath(SandbarIsland.BENCH_NAME)) as Workbench
	assert_not_null(bench, "the rental shack's workbench")
	if bench == null:
		return
	var picked: Dictionary[StringName, int] = {}
	for find: WorldItem in _finds(trip_session):
		if find.is_queued_for_deletion() or not SHACK.has(find.item_id):
			continue
		if find.global_position.distance_to(bench.global_position) > 5.0 * PlayerBody.TILE_SIZE:
			continue
		body.global_position = find.global_position
		var before: int = body.inventory.count_id(find.item_id)
		find.interactable.interacted.emit(body)
		picked[find.item_id] = picked.get(find.item_id, 0) + body.inventory.count_id(find.item_id) - before
	assert_gte(picked.get(&"tabla_surf", 0), 1, "a board at the shack")
	assert_eq(picked.get(&"tarp", 0), 1)
	assert_eq(picked.get(&"hardwood", 0), 1)
	assert_eq(picked.get(&"rope", 0), 2)
	var trip := trip_session.get_node("Routes") as IslandRoutes
	trip.discover_check()
	assert_true(trip.is_discovered(&"tabla"), "a board in hand: the way is seen")
	# Rigged at the bench: 60 s of work.
	body.global_position = bench.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_true(trip_session.craft_for(1, &"vela_tabla", trip_session.get_path_to(bench)), "the sail board is chosen at the bench")
	body.crafter.advance(59.0)
	assert_eq(body.inventory.count_id(&"tabla_vela"), 0, "not before a minute's work")
	body.crafter.advance(1.5)
	assert_eq(body.inventory.count_id(&"tabla_vela"), 1, "rigged")
	assert_eq(body.inventory.count_id(&"tabla_surf"), picked.get(&"tabla_surf", 0) - 1)
	assert_eq(body.inventory.count_id(&"tarp"), 0)
	# Off on the trade wind.
	WeatherManager.sky.weather.start_weather(&"brisa")
	var slot: int = _slot_of(body, &"tabla_vela")
	assert_true(trip_session.use_for(1, slot, 0, 0), "the board in the trade wind")
	assert_eq(trip.route_left_by(1), &"tabla")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"tabla")
	assert_eq(crossing.boards.size(), 1, "one board, one rider")
	assert_eq(crossing.route.duration_s, Vector2(30, 40), "the fastest way across")
	crossing.plan = CrossingPlan.create(40.0)
	CrossingRig.run(crossing, 40.0)
	assert_true(await wait_until(func() -> bool: return shell.island != null and shell.island.layout.id != generated.layout.id and not trip_session.body(1).left_island, 30.0), "the lone rider lands on the next island")
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_eq(trip_session.body(1).inventory.count_id(&"tabla_vela"), 0, "the board is lost on arrival")
	assert_null(trip_session.get_node_or_null("Raft"), "a board never comes back as a raft")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
