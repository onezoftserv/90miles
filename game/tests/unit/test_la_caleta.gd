extends GutTest
## la-caleta (escape-routes "Ramón's cove on the coast cay", "A named skipper's boat takes one
## boatload"; npcs-dialogue "A skipper talks at his moored boat"), the content and the rules with no
## session: the coast cay lists La Esperanza II as a rolled row (Ramón, 40%) and its mooring as a
## route start with no POI; four runs in ten roll it and the island as drawn never does; the route
## asks three nails and seats three, and crosses as his fishing boat; the built island reads the
## mooring with no decor, the boat lies on the bay's water beside it and Ramón can stand on the sand by
## her; of four players the payer and the two nearest the boat ride; a named skipper's boat takes one
## boatload and a nameless one does not; his lines at the boat fit the talk panel and his memory lines
## fit both trips. The run with exactly 1 player is test_la_caleta_solo.gd; host and clients,
## test_la_caleta_net.gd.

const ROUTE: StringName = &"esperanza_ii"
const COAST: StringName = &"coast_cay"
const RAMON: StringName = &"ramon"
## The sand at the bay's north-east corner, under the rocky point.
const MOORING: Vector2i = Vector2i(57, 28)
## Island hashes standing in for 400 runs' coast cays.
const HASHES: int = 400
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const TILE: float = PlayerBody.TILE_SIZE


func _coast() -> IslandLayoutData:
	return GameState.content.get_entry(&"islands", COAST) as IslandLayoutData


func _route() -> RouteData:
	return GameState.content.get_entry(&"routes", ROUTE) as RouteData


func _body(at_tiles: float) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.global_position = Vector2(at_tiles * TILE, 0.0)
	return body


func _list(bodies: Array) -> Array[PlayerBody]:
	var list: Array[PlayerBody] = []
	for body: PlayerBody in bodies:
		list.append(body)
	return list


func test_the_cove_is_a_row_of_the_coast_cay() -> void:
	var coast := _coast()
	assert_eq(coast.route_ids, [&"raft"] as Array[StringName], "the raft stays the island's guarantee")
	assert_eq(coast.route_rows.size(), 1)
	var row: ChainRouteEntryData = coast.route_rows[0] if not coast.route_rows.is_empty() else null
	assert_not_null(row)
	if row == null:
		return
	assert_eq(row.route_id, ROUTE)
	assert_almost_eq(row.chance, 0.4, 0.0001, "docs/ISLANDS.md: Ramón's cove, 40%")
	assert_eq(row.starter_npc_id, RAMON, "La Esperanza II is Ramón's")
	assert_false(row.guaranteed)
	assert_false(row.hint_es.is_empty() or row.hint_en.is_empty())
	assert_string_contains(row.hint_es, "tres clavos")
	assert_eq(coast.route_starts.get(ROUTE), MOORING, "moored in the bay's corner under the rocks")
	assert_false(coast.route_start_pois.has(ROUTE), "no POI: the boat and the man are the place")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_four_runs_in_ten_roll_the_cove_and_the_drawn_cay_never_does() -> void:
	var copy := _coast().duplicate() as IslandLayoutData
	var rolled: int = 0
	for i: int in HASHES:
		copy.set_meta(IslandSource.ART_KEY_META, StringName(("la-caleta %d" % i).sha256_text()))
		var ids: Array[StringName] = IslandRoutes.offered_ids(copy)
		assert_eq(ids[0], &"raft", "the raft first")
		if ids.has(ROUTE):
			rolled += 1
			assert_eq(ids, [&"raft", ROUTE] as Array[StringName], "the boat once, after the raft")
	assert_between(rolled, 120, 200, "four runs in ten, of %d islands" % HASHES)
	assert_eq(IslandRoutes.offered_ids(_coast()), [&"raft"] as Array[StringName], "no island hash, no roll")
	var resolved: Dictionary = IslandSource.resolve(COAST, 2, 0)
	assert_false(IslandRoutes.offered_ids(resolved["layout"]).has(ROUTE), "run seed 0 is the coast cay as drawn")


func test_the_deal_is_three_nails_and_three_seats_on_his_fishing_boat() -> void:
	var route := _route()
	assert_not_null(route, "resources/routes/esperanza_ii.tres")
	if route == null:
		return
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING, "boarded at the boat")
	assert_eq(route.requirements.size(), 1, "El trato: the price, nothing else")
	var price: ConditionData = route.requirements[0]
	assert_eq([price.kind, price.ref_id, roundi(price.amount), price.scope], [ConditionData.Kind.HAS_ITEM, &"nails", 3, ConditionData.Scope.ACTOR], "three nails, in one player's hands")
	assert_true(price.consume, "taken from the payer at the start")
	assert_false(price.negate)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.FIXED)
	assert_eq(route.capacity, 3, "she holds four and he counts himself")
	assert_true(route.rider_requirements.is_empty(), "the riders pay nothing")
	assert_eq(route.vessel, DataEnums.Vessel.BOAT)
	assert_false(route.vessel_kept_on_arrival, "he keeps his boat")
	assert_true(route.seen_at_launch, "a launch the patrol sees does not start")
	assert_almost_eq(route.success_chance, 1.0, 0.0001, "moored and expecting you: he never goes past")
	var boat := GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData
	for field: StringName in [&"vessel_integrity", &"duration_s", &"shark_multiplier", &"squall_damage_multiplier", &"threat_multiplier", &"board_radius_tiles"]:
		assert_eq(route.get(field), boat.get(field), "%s as his fishing boat" % field)
	var text := HudText.load_default()
	assert_eq(text.prompt_verbs.get(&"route_esperanza_ii"), PackedStringArray(["Subir a", "Board"]))
	assert_string_contains(String(text.prompt_labels.get(&"route_esperanza_ii", PackedStringArray(["", ""]))[0]), "tres clavos", "the prompt states the price")
	assert_string_contains(route.description_es, "Caben cuatro y él se cuenta")


func test_the_built_island_reads_the_mooring_and_ramon_stands_by_his_boat() -> void:
	var built := IslandLayout.build(_coast())
	assert_eq(built.problems(), PackedStringArray())
	assert_eq(built.route_starts.get(ROUTE), MOORING)
	for spot: Dictionary in built.decor:
		assert_ne(spot["cell"], MOORING, "no decor at the mooring")
	var water: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, MOORING, [])
	assert_lte(Vector2(water - MOORING).length(), 2.0, "the boat lies on the bay's water by the mooring: %s" % water)
	var stand: Vector2i = NpcPlacement.cell_for(built, water)
	assert_ne(stand, NpcPlacement.NO_CELL)
	assert_lte(Vector2(stand - water).length(), 2.0, "Ramón on the sand beside her: %s" % stand)
	var steps: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
	assert_true(steps.has(stand), "a player can walk to him from the landing")
	assert_between(steps.get(stand, 0), 40, 80, "a trip from the landing, not a step")
	var from_him: Dictionary[Vector2i, int] = built.walk_distances_from(stand)
	var nails_near: bool = false
	for pickup: Dictionary in built.pickups:
		if pickup.get("item_id") == &"nails" and from_him.get(pickup["cell"], 999) <= 30:
			nails_near = true
	assert_true(nails_near, "the watch post's nails are a short walk from him")


func test_a_start_must_be_offered_or_rolled_and_an_offered_one_needs_its_poi() -> void:
	var unrolled := _coast().duplicate() as IslandLayoutData
	unrolled.route_rows = [] as Array[ChainRouteEntryData]
	assert_string_contains(" ".join(IslandLayout.build(unrolled).problems()), "which the island does not offer")
	var offered := _coast().duplicate() as IslandLayoutData
	offered.route_ids = [&"raft", ROUTE] as Array[StringName]
	assert_string_contains(" ".join(IslandLayout.build(offered).problems()), "names no POI")


func test_the_payer_and_the_two_nearest_the_boat_ride() -> void:
	var route := _route()
	var near := _body(1.0)
	var mid := _body(2.0)
	var payer := _body(3.0)
	var last := _body(4.0)
	var riders := RouteLauncher.riders(route, payer, _list([near, mid, payer, last]), Vector2.ZERO)
	assert_eq(riders, _list([payer, near, mid]), "the payer first, then the two nearest the boat")
	assert_false(riders.has(last), "the fourth stays and finds another way")
	assert_eq(RouteLauncher.riders(route, payer, _list([payer]), Vector2.ZERO), _list([payer]), "solo: the payer alone")


func test_a_named_skippers_boat_takes_one_boatload() -> void:
	var routes := IslandRoutes.new()
	autofree(routes)
	routes.carriers[ROUTE] = RAMON
	var route := _route()
	var cove := RouteSighting.new()
	autofree(cove)
	cove.route = route
	routes.sightings[ROUTE] = cove
	assert_true(routes.leaves_with_riders(ROUTE), "a boat with a skipper's name")
	assert_true(routes.carrier_ready(route), "moored: he takes the party")
	routes._depart(ROUTE, [1] as Array[int])
	assert_true(cove.gone, "gone with its riders")
	assert_eq(cove.stage(), RouteSighting.Stage.GONE)
	assert_false(routes.carrier_ready(route), "and takes nobody more")
	assert_false(cove.shown())
	# A boat no one carries by name (a reef's fishing boat) is not gone when it takes riders.
	var reef := GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData
	var lamp := RouteSighting.new()
	autofree(lamp)
	lamp.route = reef
	routes.sightings[reef.id] = lamp
	assert_false(routes.leaves_with_riders(reef.id))
	routes._depart(reef.id, [2] as Array[int])
	assert_false(lamp.gone, "no name, no single boatload")
	assert_true(routes.carrier_ready(reef))


func test_his_lines_at_the_boat_and_his_memory_of_either_trip() -> void:
	var ramon := GameState.content.get_entry(&"npcs", RAMON) as NpcData
	var talk := NpcTalk.create(ramon, GameState.content, 5)
	var greet: Array[StringName] = talk.state_lines(&"esperanza_ii_greet", 1)
	assert_eq(greet.size(), 5, "his boat, the price, the seats, the night")
	if greet.size() == 5:
		assert_string_contains(talk.line(greet[1]).text_es, "La Esperanza II")
		assert_string_contains(talk.line(greet[2]).text_es, "tres clavos")
		assert_string_contains(talk.line(greet[3]).text_es, "caben cuatro y yo me cuento")
		assert_string_contains(talk.line(greet[4]).text_es, "de noche")
	# By day his ready line says to wait for the dark: a variant for any phase but the night.
	var by_day: DialogueStateData = null
	for state: DialogueStateData in talk.dialogue.states:
		if state.state == &"esperanza_ii_ready" and not state.conditions.is_empty():
			by_day = state
	assert_not_null(by_day, "a ready line for the day")
	if by_day != null:
		var gate: ConditionData = by_day.conditions[0]
		assert_eq([gate.kind, gate.phase, gate.negate], [ConditionData.Kind.DAY_PHASE_IS, DataEnums.DayPhase.NIGHT, true], "any phase but the night")
		assert_gt(by_day.priority, 0)
	var sizes: Dictionary[StringName, int] = {}
	for state: DialogueStateData in talk.dialogue.states:
		if String(state.state).begins_with("esperanza_ii_"):
			sizes[state.state] = state.lines.size()
			# gente-con-memoria: a second greeting at the boat, for whoever met him at his traps.
			if not String(state.state).begins_with("esperanza_ii_greet"):
				assert_eq(state.pick, DialogueStateData.Pick.CYCLE, "%s rotates" % state.state)
	assert_gte(sizes.get(&"esperanza_ii_ready", 0), 1)
	assert_gte(sizes.get(&"esperanza_ii_chat", 0), 2)
	# Every line has its English, fits the talk panel and speaks Cuban (the shared people check).
	var rig := PeopleRig.new(self, "la_caleta")
	assert_gt(rig.check_dialogue(ramon.dialogue_id, RAMON), 20)
	# His memory lines fit a ride off the sandbar and one out of the cove.
	for id: StringName in [&"ramon_greet_rode_1", &"ramon_greet_rode_2"]:
		var said: String = talk.line(id).text_es
		assert_false(said.contains("banco"), "%s names no sandbar" % id)
		assert_false(said.contains("no te lo cobro"), "%s: the cove's trip was paid" % id)
	assert_string_contains(talk.line(&"ramon_greet_rode_1").text_es, "La Esperanza")


func test_a_rule_may_name_a_handmade_island() -> void:
	var npc := NpcData.new()
	npc.presence = NpcData.Presence.STANDING
	var rule := NpcSpawnRuleData.new()
	rule.layout_ids = [COAST] as Array[StringName]
	npc.spawn_rules = [rule] as Array[NpcSpawnRuleData]
	assert_eq(NpcPlacement.rule_for(npc, COAST, 2), rule, "on the island it names")
	assert_null(NpcPlacement.rule_for(npc, &"reef_traps", 2), "and nowhere else")
	rule.chain_ids = [&"reef_traps"] as Array[StringName]
	assert_eq(NpcPlacement.rule_for(npc, &"reef_traps", 3), rule, "either list holds")
	assert_eq(NpcPlacement.rule_for(npc, COAST, 2), rule)
	rule.chain_ids = [] as Array[StringName]
	rule.layout_ids = [] as Array[StringName]
	assert_eq(NpcPlacement.rule_for(npc, &"sandbar", 1), rule, "both empty: any island")
	assert_eq(rule.get_reference_fields().get(&"layout_ids"), &"islands", "the content check holds them to islands/")
