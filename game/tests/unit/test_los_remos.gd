extends GutTest
## los-remos: the lighthouse keeper's rowboat (escape-routes "The rowboat", "Mending the rowboat",
## "The rowboat's crossing", "Care step holds"; island-generation "A starter the island already
## stands"). The route reads from data; a care step takes each unit in its own hold when it names one
## and in the carrier's usual hold otherwise (the wreck's steps keep theirs); every lighthouse offers
## the raft and the rowboat beside one or two of the other four, the rowboat starting on the dock's
## cell with no second dock and nothing laid again, its carrier on the water beside it, and the text
## round-trips it; the mangrove's skiff is placed as before; the rowboat's sheets load; its crossing
## rides out a squall at three quarters of the hit with nobody thrown off, on its own deck. The
## 1-player cases are in test_los_remos_solo.gd, the networked ones in test_los_remos_net.gd.

const ROUTE: StringName = &"bote_remos"
const CHAIN: StringName = &"lighthouse_caridad"
const DOCK: StringName = &"lighthouse_dock"
const INDEX: int = 4
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]
## The lighthouse's rolled routes beside the raft and the rowboat.
const OTHERS: Array[StringName] = [&"gulf_stream", &"fishing_boat", &"dolphins", &"tarp_sail"]
const K := CrossingBeat.Kind
const FRAMES_TO_SETTLE: int = 2

var catalog: ContentCatalog
var chain: ChainData
var route: RouteData
var _islands: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	route = catalog.get_entry(&"routes", ROUTE) as RouteData


func after_each() -> void:
	NetManager.leave()


func _island(seed_value: int) -> GeneratedIsland:
	if not _islands.has(seed_value):
		_islands[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _islands[seed_value]


# A carrier of a copy of the shipped route `route_id`, showing on any climate, in no session.
func _sighting(route_id: StringName) -> RouteSighting:
	var copy := (catalog.get_entry(&"routes", route_id) as RouteData).duplicate() as RouteData
	copy.requirements = [] as Array[ConditionData]
	var sighting := RouteSighting.new()
	sighting.name = RouteSighting.node_name(copy.id)
	sighting.route = copy
	sighting.climate = ClimateState.new()
	add_child_autofree(sighting)
	return sighting


func test_the_rowboat_reads_from_data() -> void:
	assert_not_null(route, "the route loads")
	if route == null:
		return
	assert_eq(route.name_es, "El bote de remos")
	assert_eq(route.name_en, "The rowboat")
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING, "a carrier on the water")
	assert_true(route.requirements.is_empty(), "no clock or weather: it is there at any hour")
	assert_eq(route.reveal_radius_tiles, 10, "found within 10 tiles")
	assert_eq(route.capacity_mode, RouteData.CapacityMode.ALL, "everyone beside it")
	assert_eq(route.board_radius_tiles, 5)
	assert_true(route.seen_at_launch, "the patrol, where there is one, sees it leave")
	assert_eq(route.free_hold_s, 8.0, "bailing it is an 8 s hold")
	assert_true(route.care_is_repair, "a repair: a companion who mends faster shortens it")
	assert_eq(route.care_steps.size(), 1, "one step: the oars")
	var oars: CareStepData = route.care_steps[0]
	assert_eq(oars.item_ids, [&"hardwood", &"shovel_oar"] as Array[StringName], "a hardwood to shape, or a ready oar")
	assert_eq(oars.count, 2, "two oars")
	assert_eq(oars.prompt_id, &"oar_bote_remos")
	assert_eq(oars.hold_s, 12.0, "each oar shaped in a 12 s hold")
	assert_eq(route.care_units(), 2)
	assert_eq(route.care_items_at(0), [&"hardwood", &"shovel_oar"] as Array[StringName])
	assert_eq(route.care_step_progress(1), Vector2i(1, 2), "one oar of two")
	assert_true(route.care_items_at(2).is_empty())
	assert_eq(route.island_finds, {&"hardwood": 2} as Dictionary[StringName, int], "the island lays two hardwood, one stack")
	assert_eq(route.vessel, DataEnums.Vessel.BOAT)
	assert_eq(route.vessel_integrity, 120)
	assert_false(route.vessel_kept_on_arrival, "not beached on the next island")
	assert_eq(route.duration_s, Vector2(75, 90), "slower than the raft")
	assert_eq(route.threat_multiplier, 1.0)
	assert_eq(route.shark_multiplier, 0.75)
	assert_eq(route.squall_damage_multiplier, 0.75)
	assert_true(route.dump_triggers.is_empty(), "it has sides: nobody is thrown off")
	assert_false(route.description_es.is_empty() or route.description_en.is_empty())
	var words := HudText.load_default()
	for id: StringName in [&"route_bote_remos", &"free_bote_remos", &"oar_bote_remos"]:
		assert_eq(words.prompt_verbs.get(id, PackedStringArray()).size(), 2, String(id))
		assert_eq(words.prompt_labels.get(id, PackedStringArray()).size(), 2, String(id))
	assert_eq(ContentValidator.validate(catalog), PackedStringArray())


func test_the_lighthouse_row_guarantees_it_at_the_dock() -> void:
	var row: ChainRouteEntryData = null
	for each: ChainRouteEntryData in chain.routes:
		if each.route_id == ROUTE:
			row = each
	assert_not_null(row, "the lighthouse lists the rowboat")
	if row == null:
		return
	assert_true(row.guaranteed, "on every run")
	assert_eq(row.starter_poi_id, DOCK, "it starts at the dock")
	assert_true(row.starter_required)
	assert_true(chain.guaranteed_poi_ids.has(DOCK), "and the dock always stands")
	assert_string_contains(row.hint_es, "remos")
	assert_string_contains(row.hint_en, "oars")
	assert_eq(chain.route_count, Vector2i(3, 4), "the raft, the rowboat and one or two more")


func test_a_care_step_names_its_own_hold() -> void:
	assert_eq(route.care_hold_at(0), 12.0, "the first oar")
	assert_eq(route.care_hold_at(1), 12.0, "the second")
	assert_eq(route.care_hold_at(2), 0.0, "nothing left to give")
	var wreck := catalog.get_entry(&"routes", &"wreck_repair") as RouteData
	for given: int in wreck.care_units() + 1:
		assert_eq(wreck.care_hold_at(given), 0.0, "the wreck's steps name no hold (%d)" % given)
	# A feeding comes before the steps and names no hold of its own.
	var fed := RouteData.new()
	fed.feed_item_id = &"raw_fish"
	fed.feed_count = 2
	var step := CareStepData.new()
	step.item_ids = [&"rope"] as Array[StringName]
	step.count = 2
	step.hold_s = 5.0
	fed.care_steps = [step] as Array[CareStepData]
	var holds: Array[float] = []
	for given: int in 5:
		holds.append(fed.care_hold_at(given))
	assert_eq(holds, [0.0, 0.0, 5.0, 5.0, 0.0] as Array[float], "the feeding, then the step's own hold")
	assert_eq(fed.care_hold_at(-3), 0.0, "fewer than none given is none")


func test_the_oars_take_twelve_seconds_and_the_wrecks_nails_one() -> void:
	NetManager.start_solo()
	var boat := _sighting(ROUTE)
	var hands := Node2D.new()
	add_child_autofree(hands)
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "swamped")
	assert_eq(boat.hold_time_for(hands), 8.0, "bailing")
	assert_eq(boat.prompt_id, &"free_bote_remos")
	boat.set_care(true, 0, false)
	assert_eq(boat.stage(), RouteSighting.Stage.FEED)
	assert_eq(boat.hold_time_for(hands), 12.0, "the first oar")
	assert_eq(boat.prompt_id, &"oar_bote_remos")
	boat.set_care(true, 1, false)
	assert_eq(boat.hold_time_for(hands), 12.0, "the second")
	boat.set_care(true, 2, false)
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE)
	assert_eq(boat.hold_time_for(hands), RouteSighting.HOLD_S, "boarding is the usual press")
	assert_eq(boat.prompt_id, &"route_bote_remos")
	var wreck := _sighting(&"wreck_repair")
	wreck.set_care(true, 0, false)
	assert_eq(wreck.stage(), RouteSighting.Stage.FEED)
	assert_eq(wreck.hold_time_for(hands), RouteSighting.HOLD_S, "the wreck's nails keep their short hold")


func test_every_lighthouse_offers_the_rowboat_at_its_dock() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_eq(layout.route_ids.slice(0, 2), [&"raft", ROUTE] as Array[StringName], "seed %d: the raft, then the rowboat" % seed_value)
		assert_between(layout.route_ids.size(), 3, 4, "seed %d: and one or two more" % seed_value)
		for id: StringName in layout.route_ids.slice(2):
			assert_true(OTHERS.has(id), "seed %d: %s is one of the other four" % [seed_value, id])
		var dock: Vector2i = layout.poi_cells[DOCK]
		assert_eq(layout.route_starts.get(ROUTE, Vector2i(-1, -1)), dock, "seed %d: the rowboat starts on the dock's cell" % seed_value)
		assert_eq(layout.route_start_pois.get(ROUTE, &""), DOCK, "seed %d: its starter is the dock" % seed_value)
		assert_eq(built.route_starts.get(ROUTE, Vector2i(-1, -1)), dock, "seed %d: the built island reads it back" % seed_value)
		var placed: int = 0
		for poi: Dictionary in island.pois:
			if poi["id"] == DOCK:
				placed += 1
		assert_eq(placed, 1, "seed %d: one dock placed" % seed_value)
		var drawn: Array[Vector2i] = []
		for entry: Dictionary in built.decor:
			if entry["decor_id"] == DOCK:
				drawn.append(entry["cell"])
		assert_eq(drawn, [dock] as Array[Vector2i], "seed %d: one dock drawn, on its cell" % seed_value)
		var loot: Dictionary[StringName, int] = {}
		for pickup: Dictionary in built.pickups:
			loot[pickup["item_id"]] = loot.get(pickup["item_id"], 0) + int(pickup["count"])
		assert_eq(loot.get(&"inner_tube", 0), 2, "seed %d: the dock's two fenders, laid once" % seed_value)
		assert_eq(loot.get(&"hardwood", 0), 0, "seed %d: the hardwood is the route's find, laid on the run" % seed_value)
		# Its carrier floats on the shore water nearest the dock.
		var carrier: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, dock, [] as Array[Vector2i])
		assert_true(TerrainQuery.is_water(built.terrain.terrain_at(carrier)), "seed %d: on the water" % seed_value)
		assert_lte(maxi(absi(carrier.x - dock.x), absi(carrier.y - dock.y)), 2, "seed %d: tied at the dock" % seed_value)


func test_the_text_round_trip_keeps_one_dock() -> void:
	var island := _island(3)
	var text: String = IslandLayoutWriter.write(island.layout)
	var dock: Vector2i = island.layout.poi_cells[DOCK]
	assert_true(text.contains("start %s %s %d %d" % [ROUTE, DOCK, dock.x, dock.y]), "the start names the dock's cell")
	assert_true(text.contains("poi %s %d %d" % [DOCK, dock.x, dock.y]), "and the dock stands there")
	var back: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(back, "the text parses")
	if back == null:
		return
	assert_eq(back.route_starts, island.layout.route_starts)
	assert_eq(back.route_start_pois, island.layout.route_start_pois)
	assert_eq(back.poi_cells, island.layout.poi_cells)
	assert_eq(IslandLayoutWriter.write(back), text, "and writes back the same")
	var rebuilt := IslandLayout.build(back)
	assert_eq(rebuilt.problems(), PackedStringArray(), "the text builds clean")
	var drawn: Array[Vector2i] = []
	for entry: Dictionary in rebuilt.decor:
		if entry["decor_id"] == DOCK:
			drawn.append(entry["cell"])
	assert_eq(drawn, [dock] as Array[Vector2i], "the read island draws one dock, on its cell")
	assert_eq(rebuilt.poi_cells[DOCK], dock)
	assert_eq(rebuilt.route_starts[ROUTE], dock)


func test_a_starter_the_island_has_not_placed_is_placed_as_before() -> void:
	var mangrove := catalog.get_entry(&"chains", &"mangrove_maze") as ChainData
	for seed_value: int in SEEDS:
		var island := IslandGenerator.generate(seed_value, 3, mangrove)
		assert_false(island.fallback, "seed %d: generated" % seed_value)
		var layout: IslandLayoutData = island.layout
		assert_eq(layout.route_start_pois.get(&"esquife", &""), &"esquife_varado", "seed %d: the skiff's own starter" % seed_value)
		assert_false(layout.poi_cells.has(&"esquife_varado"), "seed %d: not one of the standing POIs" % seed_value)
		var start: Vector2i = layout.route_starts[&"esquife"]
		for poi: Dictionary in island.pois:
			assert_ne(poi["anchor"], start, "seed %d: on a cell of its own, not on %s" % [seed_value, poi["id"]])
		var drawn: int = 0
		for entry: Dictionary in island.built.decor:
			if entry["decor_id"] == &"esquife_varado":
				drawn += 1
		assert_eq(drawn, 1, "seed %d: drawn once" % seed_value)


func test_the_rowboat_has_its_own_sheets() -> void:
	var art := SightingArt.standard()
	var frames: SpriteFrames = art.route_frames.get(ROUTE)
	assert_not_null(frames, "the rowboat's own sighting sheet")
	if frames != null:
		for name: StringName in [SightingArt.WRECK_SUNK, SightingArt.WRECK_BAILED, SightingArt.WRECK_MENDED]:
			assert_true(frames.has_animation(name), name)
			if frames.has_animation(name):
				assert_eq(frames.get_frame_count(name), 2, "%s bobs over two frames" % name)
				assert_eq(frames.get_frame_texture(name, 0).get_size(), Vector2(64, 40), "a rowboat two people sit in")
	assert_eq(art.frames_for_route(route), frames)
	assert_eq(art.animation_for_route(route, RouteSighting.Stage.FREE), SightingArt.WRECK_SUNK, "swamped until bailed")
	assert_eq(art.animation_for_route(route, RouteSighting.Stage.FEED), SightingArt.WRECK_BAILED, "bailed while the oars go in")
	assert_eq(art.animation_for_route(route, RouteSighting.Stage.RIDE), SightingArt.WRECK_MENDED, "its oars aboard")
	var decks := StructureArtData.standard()
	var deck: SpriteFrames = decks.route_decks.get(ROUTE)
	assert_not_null(deck, "its own deck on the crossing")
	if deck == null:
		return
	for name: StringName in [StructureArt.RAFT_WHOLE, StructureArt.RAFT_WORN, StructureArt.RAFT_BREAKING]:
		assert_true(deck.has_animation(name), name)
		if deck.has_animation(name):
			assert_eq(deck.get_frame_texture(name, 0).get_size(), Vector2(96, 80), "a boat's frame, the 4x2 deck in its middle")


func test_the_rowboat_rides_out_a_squall_with_nobody_thrown_off() -> void:
	var crossing := CrossingRig.make(self, ROUTE, 1, 0.0, 80.0, [CrossingRig.beat(1.0, K.SQUALL)])
	assert_eq(crossing.integrity.value, 120.0, "a boat of integrity 120")
	CrossingRig.run(crossing, 1.1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "it has sides: nobody is thrown off")
	assert_lt(crossing.integrity.value, 120.0)
	assert_gte(crossing.integrity.value, 120.0 - CrossingTuning.standard().squall_hit * 0.75 - 0.001, "three quarters of the squall's hit")


func test_the_rowboat_sails_on_its_own_deck() -> void:
	var crossing := CrossingRig.make(self, ROUTE, 1, 0.0, 80.0)
	await wait_process_frames(FRAMES_TO_SETTLE)
	var deck := crossing.get_node("Deck") as CrossingDeck
	var art := StructureArtData.standard()
	var own: SpriteFrames = art.route_decks.get(ROUTE)
	assert_not_null(own)
	if own == null:
		return
	assert_true(deck.visible)
	assert_eq(deck.texture, own.get_frame_texture(deck.frame_name, 0), "the rowboat, not the fishing boat")
